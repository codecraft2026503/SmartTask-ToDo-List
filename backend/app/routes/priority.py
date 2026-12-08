from flask import Blueprint, jsonify, request
from flask_jwt_extended import jwt_required

from ..extensions import db
from ..services.priority_engine import recalc_all
from ..utils.security import current_user, error
from ..utils.validators import clamp_int

bp = Blueprint("priority", __name__, url_prefix="/api/priority")


@bp.put("/energy")
@jwt_required()
def set_energy():
    u, d = current_user(), request.get_json(silent=True) or {}
    if d.get("energy") not in (1, 2, 3):
        return error("energy must be 1 (low), 2 (mid) or 3 (high)")
    u.energy = clamp_int(d["energy"], 1, 3, 2)
    db.session.commit()
    tasks = recalc_all(u, log=True)
    return jsonify(energy=u.energy, tasks=[t.to_dict() for t in sorted(tasks, key=lambda x: -x.priority_score)])


@bp.post("/recalculate")
@jwt_required()
def recalc():
    tasks = recalc_all(current_user(), log=True)
    return jsonify(tasks=[t.to_dict() for t in sorted(tasks, key=lambda x: -x.priority_score)])
