from ..models import PriorityLog
from ..extensions import db
from ..utils.timeutil import utcnow


def score_task(task, energy=2, now=None):
    """AI priority score: importance + deadline urgency + effort + energy fit."""
    now = now or utcnow()
    hours_left = 30.0
    if task.due_at:
        hours_left = (task.due_at - now).total_seconds() / 3600
    urgency = max(0.0, min(40.0, 30 - hours_left)) * 1.2
    imp, eff = task.importance or 3, task.effort or 2
    base = imp * 14 + urgency + (4 - eff) * 3
    energy_fit = (energy - 2) * (eff - 2) * 6  # high energy favours hard tasks
    return round(base + energy_fit)


def recalc_all(user, energy=None, log=False):
    from ..models import Task
    energy = energy or user.energy
    tasks = Task.query.filter_by(user_id=user.id, status="pending").all()
    for t in tasks:
        t.priority_score = score_task(t, energy)
        if log:
            db.session.add(PriorityLog(task_id=t.id, score=t.priority_score, energy=energy))
    db.session.commit()
    return tasks
