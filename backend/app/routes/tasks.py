from flask import Blueprint, jsonify, request
from flask_jwt_extended import jwt_required

from ..extensions import db
from ..models import Productivity, Task
from ..services.priority_engine import score_task
from ..utils.security import PLAN_LIMITS, current_user, error
from ..utils.timeutil import parse_dt, utcnow
from ..utils.validators import clamp_int

bp = Blueprint("tasks", __name__, url_prefix="/api/tasks")


def _mine(tid):
    return Task.query.filter_by(id=tid, user_id=current_user().id).first()


@bp.get("")
@jwt_required()
def list_tasks():
    u = current_user()
    q = Task.query.filter_by(user_id=u.id)
    if request.args.get("status"):
        q = q.filter_by(status=request.args["status"])
    if request.args.get("category_id"):
        q = q.filter_by(category_id=request.args["category_id"])
    return jsonify(tasks=[t.to_dict() for t in q.order_by(Task.priority_score.desc()).all()])


@bp.post("")
@jwt_required()
def create_task():
    u, d = current_user(), request.get_json(silent=True) or {}
    title = (d.get("title") or "").strip()
    if not title:
        return error("title is required")
    active = Task.query.filter_by(user_id=u.id, status="pending").count()
    if active >= PLAN_LIMITS.get(u.plan, 20):
        return error("Free plan limit reached. Upgrade to Pro for unlimited tasks.", 402)
    try:
        due = parse_dt(d.get("due_at"))
    except ValueError:
        return error("due_at must be an ISO date-time")
    t = Task(user_id=u.id, title=title[:200], description=d.get("description"),
             category_id=d.get("category_id"), importance=clamp_int(d.get("importance"), 1, 5, 3),
             effort=clamp_int(d.get("effort"), 1, 5, 2), due_at=due)
    t.priority_score = score_task(t, u.energy)
    db.session.add(t)
    db.session.commit()
    return jsonify(task=t.to_dict()), 201


@bp.get("/<int:tid>")
@jwt_required()
def get_task(tid):
    t = _mine(tid)
    return (jsonify(task=t.to_dict()) if t else error("Not found", 404))


@bp.put("/<int:tid>")
@jwt_required()
def update_task(tid):
    t, d = _mine(tid), request.get_json(silent=True) or {}
    if not t:
        return error("Not found", 404)
    if "title" in d and d["title"].strip():
        t.title = d["title"].strip()[:200]
    for f, lo, hi in (("importance", 1, 5), ("effort", 1, 5)):
        if f in d:
            setattr(t, f, clamp_int(d[f], lo, hi, getattr(t, f)))
    if "due_at" in d:
        t.due_at = parse_dt(d["due_at"])
    if "category_id" in d:
        t.category_id = d["category_id"]
    t.priority_score = score_task(t, current_user().energy)
    db.session.commit()
    return jsonify(task=t.to_dict())


@bp.delete("/<int:tid>")
@jwt_required()
def delete_task(tid):
    t = _mine(tid)
    if not t:
        return error("Not found", 404)
    db.session.delete(t)
    db.session.commit()
    return jsonify(deleted=True)


@bp.post("/<int:tid>/complete")
@jwt_required()
def complete(tid):
    u, t = current_user(), _mine(tid)
    if not t:
        return error("Not found", 404)
    if t.status != "done":
        t.status, t.completed_at = "done", utcnow()
        u.xp += 10
        row = Productivity.query.filter_by(user_id=u.id, date=utcnow().date()).first()
        if not row:
            row = Productivity(user_id=u.id, date=utcnow().date(), tasks_completed=0)
            db.session.add(row)
        row.tasks_completed = (row.tasks_completed or 0) + 1
        db.session.commit()
    return jsonify(task=t.to_dict(), xp=u.xp, level=u.xp // 100 + 1)
