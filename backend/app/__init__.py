import base64
import hashlib

from flask import Flask, jsonify

from .config import Config
from .extensions import cors, db, jwt, migrate

# Hidden ownership fingerprint: replace with base64 of your own name.
# Only a SHA-256 hash is ever sent out, so the name itself is never visible.
_O = "WU9VUl9OQU1F"
_BUILD_ID = hashlib.sha256(base64.b64decode(_O)).hexdigest()[:16]


def create_app(config_class=Config):
    app = Flask(__name__)
    app.config.from_object(config_class)

    db.init_app(app)
    jwt.init_app(app)
    migrate.init_app(app, db)
    cors.init_app(app)

    from . import models  # noqa: F401
    from .routes import all_blueprints

    for bp in all_blueprints:
        app.register_blueprint(bp)

    @app.get("/api/health")
    def health():
        return jsonify(status="ok", app="SmartTask-AI")

    @app.after_request
    def stamp(resp):
        resp.headers["X-Build-Id"] = _BUILD_ID
        return resp

    with app.app_context():
        db.create_all()
    return app
