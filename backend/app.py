"""App factory for the local SmartFit Weather REST API."""

import os
from pathlib import Path

from flask import Flask, jsonify
from werkzeug.exceptions import HTTPException

from .db import close_db, get_db, init_db
from .workouts import workouts


def create_app(database=None):
    instance_path = Path(__file__).resolve().parent / "instance"
    app = Flask(__name__, instance_path=str(instance_path))
    database = database or os.environ.get("SMARTFIT_DATABASE")
    app.config["DATABASE"] = str(database or instance_path / "workouts.sqlite3")
    Path(app.config["DATABASE"]).parent.mkdir(parents=True, exist_ok=True)
    app.teardown_appcontext(close_db)
    app.register_blueprint(workouts)

    @app.get("/health")
    def health():
        get_db().execute("SELECT 1 FROM workouts LIMIT 1").fetchone()
        return jsonify(status="ok")

    @app.errorhandler(HTTPException)
    def http_error(error):
        response = error.get_response()
        message = error.description if error.code < 500 else "Internal server error."
        response.data = app.json.dumps(
            {"error": {"status": error.code, "message": message}}
        )
        response.content_type = "application/json"
        return response

    with app.app_context():
        init_db()

    return app
