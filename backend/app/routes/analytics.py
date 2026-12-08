from datetime import timedelta

from flask import Blueprint, jsonify
from flask_jwt_extended import jwt_required

from ..models import Category, Productivity, Task
from ..utils.security import current_user
from ..utils.timeutil import utcnow

bp = Blueprint("analytics", __name__, url_prefix="/api/analytics")


@bp.get("/summary")
@jwt_required()
def summary():
    u = current_user()
    tasks = Task.query.filter_by(user_id=u.id).all()
    done = [t for t in tasks if t.status == "done"]
    cats = {c.id: c.name for c in Category.query.filter_by(user_id=u.id)}
    by_cat = {}
    for t in tasks:
        k = cats.get(t.category_id, "Uncategorised")
        by_cat[k] = by_cat.get(k, 0) + 1
    today = utcnow().date()
    week = []
    for i in range(6, -1, -1):
        d = today - timedelta(days=i)
        row = Productivity.query.filter_by(user_id=u.id, date=d).first()
        week.append(dict(date=d.isoformat(), completed=row.tasks_completed if row else 0))
    return jsonify(total=len(tasks), done=len(done),
                   completion_rate=round(len(done) / len(tasks) * 100) if tasks else 0,
                   by_category=by_cat, week=week, xp=u.xp, level=u.xp // 100 + 1)
