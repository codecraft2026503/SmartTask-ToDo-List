from flask import Blueprint, jsonify, request
from flask_jwt_extended import create_access_token, jwt_required

from ..extensions import db
from ..models import Category, User
from ..utils.security import current_user, error
from ..utils.validators import valid_email, valid_password

bp = Blueprint("auth", __name__, url_prefix="/api/auth")


@bp.post("/register")
def register():
    d = request.get_json(silent=True) or {}
    name, email, pw = (d.get("name") or "").strip(), (d.get("email") or "").strip().lower(), d.get("password")
    if not name or not valid_email(email) or not valid_password(pw):
        return error("Valid name, email and password (min 6 chars) required")
    if User.query.filter_by(email=email).first():
        return error("Email already registered", 409)
    u = User(name=name, email=email)
    u.set_password(pw)
    db.session.add(u)
    db.session.flush()
    for n, c in (("Work", "#7c5cff"), ("Health", "#16d6c4"), ("Study", "#ff5ca8"), ("Home", "#ffb84d")):
        db.session.add(Category(user_id=u.id, name=n, color=c))
    db.session.commit()
    return jsonify(token=create_access_token(identity=str(u.id)), user=u.to_dict()), 201


@bp.post("/login")
def login():
    d = request.get_json(silent=True) or {}
    u = User.query.filter_by(email=(d.get("email") or "").strip().lower()).first()
    if not u or not u.check_password(d.get("password") or ""):
        return error("Invalid email or password", 401)
    return jsonify(token=create_access_token(identity=str(u.id)), user=u.to_dict())


@bp.get("/me")
@jwt_required()
def me():
    return jsonify(user=current_user().to_dict())
