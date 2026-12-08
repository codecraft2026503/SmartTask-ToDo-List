from ..extensions import db
from ..utils.timeutil import utcnow


class PriorityLog(db.Model):
    """History of AI scores so the model can learn from past behaviour later."""
    __tablename__ = "priority_logs"
    id = db.Column(db.Integer, primary_key=True)
    task_id = db.Column(db.Integer, db.ForeignKey("tasks.id"), nullable=False, index=True)
    score = db.Column(db.Integer, nullable=False)
    energy = db.Column(db.Integer, default=2)
    created_at = db.Column(db.DateTime, default=utcnow)
