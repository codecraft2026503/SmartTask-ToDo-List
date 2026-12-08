from datetime import timedelta

from ..extensions import db
from ..models import Notification, Task
from ..utils.timeutil import utcnow


def notify(user_id, title):
    n = Notification(user_id=user_id, title=title)
    db.session.add(n)
    db.session.commit()
    return n


def check_deadlines(user, hours=6):
    """Create a notification for every pending task due soon (once)."""
    soon = utcnow() + timedelta(hours=hours)
    created = 0
    for t in Task.query.filter(Task.user_id == user.id, Task.status == "pending",
                               Task.due_at != None, Task.due_at <= soon).all():  # noqa: E711
        title = f"Due soon: {t.title}"
        if not Notification.query.filter_by(user_id=user.id, title=title).first():
            db.session.add(Notification(user_id=user.id, title=title))
            created += 1
    db.session.commit()
    return created
