"""Workout collection and item endpoints."""

import re
import sqlite3

from flask import Blueprint, abort, jsonify, request

from .db import get_db

workouts = Blueprint("workouts", __name__, url_prefix="/api/users")
IDENTIFIER = re.compile(r"[A-Za-z0-9_-]{1,128}")
USER_IDENTIFIER = re.compile(r"[A-Za-z0-9_-]+={0,2}")


def validate_id(value, field):
    validator = USER_IDENTIFIER if field == "userId" else IDENTIFIER
    if not isinstance(value, str) or len(value) > 128 or not validator.fullmatch(value):
        abort(400, description=f"Invalid {field}.")
    return value


def parse_workout():
    if not request.is_json:
        abort(400, description="Expected a JSON object.")
    data = request.get_json()
    if not isinstance(data, dict):
        abort(400, description="Expected a JSON object.")
    validate_id(data.get("id"), "id")
    for key in ("title", "reason"):
        value = data.get(key)
        if not isinstance(value, str) or not value.strip():
            abort(400, description=f"Expected non-empty {key}.")
    return {key: data[key] for key in ("id", "title", "reason")}


@workouts.get("/<user_id>/workouts")
def list_workouts(user_id):
    validate_id(user_id, "userId")
    rows = get_db().execute(
        "SELECT id, title, reason FROM workouts WHERE user_id = ? ORDER BY rowid",
        (user_id,),
    )
    return jsonify([dict(row) for row in rows])


@workouts.post("/<user_id>/workouts")
def create_workout(user_id):
    validate_id(user_id, "userId")
    workout = parse_workout()
    try:
        with get_db() as db:
            db.execute(
                "INSERT INTO workouts (user_id, id, title, reason) VALUES (?, ?, ?, ?)",
                (user_id, workout["id"], workout["title"], workout["reason"]),
            )
    except sqlite3.IntegrityError:
        abort(409, description="Workout ID already exists.")
    return jsonify(workout), 201


@workouts.put("/<user_id>/workouts/<workout_id>")
def update_workout(user_id, workout_id):
    validate_id(user_id, "userId")
    validate_id(workout_id, "workoutId")
    workout = parse_workout()
    if workout["id"] != workout_id:
        abort(400, description="Body ID must match workoutId.")
    with get_db() as db:
        updated = db.execute(
            "UPDATE workouts SET title = ?, reason = ? WHERE user_id = ? AND id = ?",
            (workout["title"], workout["reason"], user_id, workout_id),
        )
        if updated.rowcount == 0:
            abort(404, description="Workout not found.")
    return jsonify(workout)


@workouts.delete("/<user_id>/workouts/<workout_id>")
def delete_workout(user_id, workout_id):
    validate_id(user_id, "userId")
    validate_id(workout_id, "workoutId")
    with get_db() as db:
        deleted = db.execute(
            "DELETE FROM workouts WHERE user_id = ? AND id = ?", (user_id, workout_id)
        )
        if deleted.rowcount == 0:
            abort(404, description="Workout not found.")
    return "", 204
