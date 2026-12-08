from flask import Blueprint, jsonify
from flask_jwt_extended import jwt_required

from ..extensions import db
from ..models import Notification
from ..services.notification_service import check_deadlines
from ..utils.security import current_user, error

bp = Blueprint("notifications", __name__, url_prefix="/api/notifications")


@bp.get("")
@jwt_required()
def list_n():
    q = Notification.query.filter_by(user_id=current_user().id).order_by(Notification.id.desc())
    return jsonify(notifications=[n.to_dict() for n in q])


@bp.post("/check")
@jwt_required()
def check():
    return jsonify(created=check_deadlines(current_user()))


@bp.post("/<int:nid>/read")
@jwt_required()
def read(nid):
    n = Notification.query.filter_by(id=nid, user_id=current_user().id).first()
    if not n:
        return error("Not found", 404)
    n.is_read = True
    db.session.commit()
    return jsonify(notification=n.to_dict())
