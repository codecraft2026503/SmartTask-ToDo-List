from flask import Blueprint, jsonify, request
from flask_jwt_extended import jwt_required

from ..extensions import db
from ..models import Task, VoiceLog
from ..services.priority_engine import score_task
from ..services.voice_processor import parse_command
from ..utils.security import current_user, error
from ..utils.timeutil import utcnow

bp = Blueprint("voice", __name__, url_prefix="/api/voice")


@bp.post("/command")
@jwt_required()
def command():
    u, d = current_user(), request.get_json(silent=True) or {}
    text = (d.get("text") or "").strip()
    if not text:
        return error("text is required")
    cmd = parse_command(text)
    db.session.add(VoiceLog(user_id=u.id, transcript=text[:300], action=cmd["action"]))
    if cmd["action"] == "add":
        t = Task(user_id=u.id, title=cmd["title"], importance=cmd["importance"], effort=2, due_at=cmd["due_at"])
        t.priority_score = score_task(t, u.energy)
        db.session.add(t)
        db.session.commit()
        return jsonify(action="add", task=t.to_dict()), 201
    if cmd["action"] == "complete":
        t = Task.query.filter(Task.user_id == u.id, Task.status == "pending",
                              Task.title.ilike(f"%{cmd['title']}%")).first()
        if not t:
            db.session.commit()
            return error("No matching task found", 404)
        t.status, t.completed_at = "done", utcnow()
        u.xp += 10
        db.session.commit()
        return jsonify(action="complete", task=t.to_dict())
    db.session.commit()
    return error("Could not understand the command")
