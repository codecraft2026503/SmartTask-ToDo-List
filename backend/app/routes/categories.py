from flask import Blueprint, jsonify, request
from flask_jwt_extended import jwt_required

from ..extensions import db
from ..models import Category
from ..utils.security import current_user, error

bp = Blueprint("categories", __name__, url_prefix="/api/categories")


@bp.get("")
@jwt_required()
def list_cats():
    return jsonify(categories=[c.to_dict() for c in Category.query.filter_by(user_id=current_user().id)])


@bp.post("")
@jwt_required()
def create_cat():
    d = request.get_json(silent=True) or {}
    if not (d.get("name") or "").strip():
        return error("name is required")
    c = Category(user_id=current_user().id, name=d["name"].strip()[:60], color=d.get("color", "#7c5cff"))
    db.session.add(c)
    db.session.commit()
    return jsonify(category=c.to_dict()), 201


@bp.delete("/<int:cid>")
@jwt_required()
def delete_cat(cid):
    c = Category.query.filter_by(id=cid, user_id=current_user().id).first()
    if not c:
        return error("Not found", 404)
    db.session.delete(c)
    db.session.commit()
    return jsonify(deleted=True)
