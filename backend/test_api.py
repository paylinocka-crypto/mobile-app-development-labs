import sqlite3
import tempfile
import unittest
from pathlib import Path

from backend.app import create_app


class WorkoutApiTest(unittest.TestCase):
    path = "/api/users/demo/workouts"
    workout = {"id": "run-1", "title": "Пробіжка", "reason": "Розминка"}

    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.database = Path(folder.name) / "test.sqlite3"
        self.app = create_app(self.database)
        self.client = self.app.test_client()

    def assert_json_error(self, response, status):
        self.assertEqual(response.status_code, status)
        self.assertEqual(response.json["error"]["status"], status)
        self.assertTrue(response.json["error"]["message"])

    def test_health(self):
        response = self.client.get("/health")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json, {"status": "ok"})

    def test_crud(self):
        response = self.client.post(self.path, json=self.workout)
        self.assertEqual(response.status_code, 201)
        self.assertEqual(response.json, self.workout)
        self.assertEqual(self.client.get(self.path).json, [self.workout])
        edited = self.workout | {"title": "Ходьба"}
        item_path = self.path + "/run-1"
        response = self.client.put(item_path, json=edited)
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json, edited)
        self.assertEqual(self.client.get(self.path).json, [edited])
        response = self.client.delete(item_path)
        self.assertEqual(response.status_code, 204)
        self.assertEqual(response.data, b"")
        self.assertEqual(self.client.get(self.path).json, [])

    def test_empty_collection(self):
        response = self.client.get(self.path)
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json, [])

    def test_missing_workout(self):
        item_path = self.path + "/run-1"
        self.assert_json_error(self.client.put(item_path, json=self.workout), 404)
        self.assert_json_error(self.client.delete(item_path), 404)

    def test_duplicate(self):
        self.client.post(self.path, json=self.workout)
        response = self.client.post(self.path, json=self.workout)
        self.assert_json_error(response, 409)
        self.assertEqual(self.client.get(self.path).json, [self.workout])

    def test_invalid_json(self):
        response = self.client.post(
            self.path, data='{"id":', content_type="application/json"
        )
        self.assert_json_error(response, 400)
        self.assert_json_error(self.client.post(self.path, data="plain"), 400)

    def test_invalid_fields(self):
        invalid = [[], {}, self.workout | {"reason": None},
                   self.workout | {"id": "bad id"},
                   self.workout | {"title": 5},
                   self.workout | {"title": " "}]
        for body in invalid:
            with self.subTest(body=body):
                self.assert_json_error(self.client.post(self.path, json=body), 400)
        self.assertEqual(self.client.get(self.path).json, [])

    def test_invalid_path_or_mismatched_id(self):
        self.assert_json_error(self.client.get("/api/users/bad%20id/workouts"), 400)
        response = self.client.put(self.path + "/other", json=self.workout)
        self.assert_json_error(response, 400)

    def test_user_isolation(self):
        self.client.post(self.path, json=self.workout)
        other_path = "/api/users/another==/workouts"
        self.assertEqual(self.client.get(other_path).json, [])
        self.assert_json_error(self.client.delete(other_path + "/run-1"), 404)
        self.assertEqual(self.client.post(other_path, json=self.workout).status_code, 201)
        self.client.delete(other_path + "/run-1")
        self.assertEqual(self.client.get(self.path).json, [self.workout])

    def test_persistence_across_app_instances(self):
        self.client.post(self.path, json=self.workout)
        restarted = create_app(self.database).test_client()
        self.assertEqual(restarted.get(self.path).json, [self.workout])

    def test_json_errors_preserve_http_headers(self):
        response = self.client.patch(self.path)
        self.assert_json_error(response, 405)
        self.assertIn("GET", response.headers["Allow"])

    def test_sqlite_error_returns_sanitized_json(self):
        connection = sqlite3.connect(self.database)
        try:
            with connection:
                connection.execute("DROP TABLE workouts")
        finally:
            connection.close()
        with self.assertLogs(self.app.logger, level="ERROR"):
            response = self.client.get(self.path)
        self.assert_json_error(response, 500)
        self.assertEqual(response.json["error"]["message"], "Internal server error.")
