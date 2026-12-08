from datetime import timedelta

from flask import Blueprint, jsonify, request
from flask_jwt_extended import jwt_required

from ..extensions import db
from ..models import Subscription
from ..utils.security import PLAN_LIMITS, current_user, error
from ..utils.timeutil import utcnow

bp = Blueprint("subscriptions", __name__, url_prefix="/api/subscriptions")
PRICES = {"free": 0, "pro": 199, "team": 499}


@bp.get("/plans")
def plans():
    return jsonify(plans=[dict(plan=p, price_inr=PRICES[p], task_limit=PLAN_LIMITS[p]) for p in PRICES])


@bp.get("/current")
@jwt_required()
def current():
    u = current_user()
    s = Subscription.query.filter_by(user_id=u.id).order_by(Subscription.id.desc()).first()
    return jsonify(plan=u.plan, expires_at=s.expires_at.isoformat() if s and s.expires_at else None)


@bp.post("/subscribe")
@jwt_required()
def subscribe():
    """Demo upgrade. Connect Razorpay/Stripe here before going live."""
    u, d = current_user(), request.get_json(silent=True) or {}
    plan = d.get("plan")
    if plan not in PRICES:
        return error("plan must be free, pro or team")
    u.plan = plan
    db.session.add(Subscription(user_id=u.id, plan=plan,
                                expires_at=None if plan == "free" else utcnow() + timedelta(days=30)))
    db.session.commit()
    return jsonify(plan=u.plan)
