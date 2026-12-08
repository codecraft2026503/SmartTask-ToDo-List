from ..extensions import db


class Schedule(db.Model):
    __tablename__ = "schedules"
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False, index=True)
    date = db.Column(db.Date, nullable=False)
    blocks = db.relationship("TimeBlock", backref="schedule", cascade="all, delete-orphan")


class TimeBlock(db.Model):
    __tablename__ = "time_blocks"
    id = db.Column(db.Integer, primary_key=True)
    schedule_id = db.Column(db.Integer, db.ForeignKey("schedules.id"), nullable=False, index=True)
    task_id = db.Column(db.Integer, db.ForeignKey("tasks.id"), nullable=False)
    start_time = db.Column(db.DateTime, nullable=False)
    end_time = db.Column(db.DateTime, nullable=False)

    def to_dict(self):
        return dict(id=self.id, task_id=self.task_id, start=self.start_time.isoformat(), end=self.end_time.isoformat())
