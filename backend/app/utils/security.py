from flask import jsonify
from flask_jwt_extended import get_jwt_identity

from ..extensions import db
from ..models.user import User

# SaaS plan limits (max active tasks)
PLAN_LIMITS = {"free": 20, "pro": 10_000, "team": 10_000}


def current_user():
    uid = get_jwt_identity()
    return db.session.get(User, int(uid)) if uid else None


def error(message, code=400):
    return jsonify(error=message), code
