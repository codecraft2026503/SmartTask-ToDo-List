from datetime import date

from flask import Blueprint, jsonify, request
from flask_jwt_extended import jwt_required

from ..extensions import db
from ..models import Schedule, Task, TimeBlock
from ..services.priority_engine import recalc_all
from ..services.scheduling_engine import build_blocks
from ..utils.security import current_user, error

bp = Blueprint("scheduler", __name__, url_prefix="/api/scheduler")


def _day(s):
    try:
        return date.fromisoformat(s) if s else date.today()
    except ValueError:
        return None


@bp.post("/generate")
@jwt_required()
def generate():
    u, d = current_user(), request.get_json(silent=True) or {}
    day = _day(d.get("date"))
    if not day:
        return error("date must be YYYY-MM-DD")
    recalc_all(u)
    tasks = Task.query.filter_by(user_id=u.id, status="pending").all()
    Schedule.query.filter_by(user_id=u.id, date=day).delete()
    sch = Schedule(user_id=u.id, date=day)
    db.session.add(sch)
    db.session.flush()
    out = []
    for t, a, b in build_blocks(tasks, day):
        db.session.add(TimeBlock(schedule_id=sch.id, task_id=t.id, start_time=a, end_time=b))
        out.append(dict(task=t.title, score=t.priority_score, start=a.isoformat(), end=b.isoformat()))
    db.session.commit()
    return jsonify(date=day.isoformat(), blocks=out), 201


@bp.get("/today")
@jwt_required()
def today():
    day = _day(request.args.get("date"))
    sch = Schedule.query.filter_by(user_id=current_user().id, date=day).first()
    if not sch:
        return jsonify(date=day.isoformat(), blocks=[])
    return jsonify(date=day.isoformat(), blocks=[b.to_dict() for b in sch.blocks])
