from ..extensions import db
from ..utils.timeutil import utcnow


class Notification(db.Model):
    __tablename__ = "notifications"
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False, index=True)
    title = db.Column(db.String(200), nullable=False)
    is_read = db.Column(db.Boolean, default=False)
    created_at = db.Column(db.DateTime, default=utcnow)

    def to_dict(self):
        return dict(id=self.id, title=self.title, is_read=self.is_read, created_at=self.created_at.isoformat())


class VoiceLog(db.Model):
    __tablename__ = "voice_logs"
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False, index=True)
    transcript = db.Column(db.String(300), nullable=False)
    action = db.Column(db.String(30))
    created_at = db.Column(db.DateTime, default=utcnow)


class Subscription(db.Model):
    __tablename__ = "subscriptions"
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False, index=True)
    plan = db.Column(db.String(20), nullable=False)
    started_at = db.Column(db.DateTime, default=utcnow)
    expires_at = db.Column(db.DateTime)


class Productivity(db.Model):
    __tablename__ = "productivity"
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False, index=True)
    date = db.Column(db.Date, nullable=False)
    tasks_completed = db.Column(db.Integer, default=0)
    focus_minutes = db.Column(db.Integer, default=0)
