from werkzeug.security import check_password_hash, generate_password_hash

from ..extensions import db
from ..utils.timeutil import utcnow


class User(db.Model):
    __tablename__ = "users"
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    email = db.Column(db.String(150), unique=True, nullable=False, index=True)
    password_hash = db.Column(db.String(255), nullable=False)
    plan = db.Column(db.String(20), default="free", nullable=False)
    energy = db.Column(db.Integer, default=2, nullable=False)  # 1 low, 2 mid, 3 high
    xp = db.Column(db.Integer, default=0, nullable=False)
    created_at = db.Column(db.DateTime, default=utcnow)

    def set_password(self, pw):
        self.password_hash = generate_password_hash(pw)

    def check_password(self, pw):
        return check_password_hash(self.password_hash, pw)

    def to_dict(self):
        return dict(id=self.id, name=self.name, email=self.email, plan=self.plan,
                    energy=self.energy, xp=self.xp, level=self.xp // 100 + 1)
