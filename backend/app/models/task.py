from ..extensions import db
from ..utils.timeutil import utcnow


class Category(db.Model):
    __tablename__ = "categories"
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False, index=True)
    name = db.Column(db.String(60), nullable=False)
    color = db.Column(db.String(9), default="#7c5cff")

    def to_dict(self):
        return dict(id=self.id, name=self.name, color=self.color)


class Task(db.Model):
    __tablename__ = "tasks"
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False, index=True)
    category_id = db.Column(db.Integer, db.ForeignKey("categories.id"), nullable=True)
    title = db.Column(db.String(200), nullable=False)
    description = db.Column(db.Text)
    importance = db.Column(db.Integer, default=3)   # 1-5
    effort = db.Column(db.Integer, default=2)       # 1-5
    due_at = db.Column(db.DateTime)
    status = db.Column(db.String(20), default="pending")  # pending | done
    priority_score = db.Column(db.Integer, default=0)
    created_at = db.Column(db.DateTime, default=utcnow)
    completed_at = db.Column(db.DateTime)

    def to_dict(self):
        return dict(id=self.id, title=self.title, description=self.description,
                    category_id=self.category_id, importance=self.importance, effort=self.effort,
                    due_at=self.due_at.isoformat() if self.due_at else None, status=self.status,
                    priority_score=self.priority_score)
