import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/domain/models/workout_failure.dart';

class WorkoutApi {
  WorkoutApi({
    required this._baseUrl,
    required this._client,
    this._timeout = const Duration(seconds: 5),
  });

  final Uri _baseUrl;
  final http.Client _client;
  final Duration _timeout;
  static final _userIdPadding = RegExp(r'={1,2}$');

  Future<List<Workout>> getWorkouts(String userId) => _request(
    'GET',
    userId,
    decode: (response) {
      final Object? json = _json(response);
      if (json is! List<Object?>) {
        throw const FormatException('Expected a workout list');
      }
      final ids = <String>{};
      return json
          .map((item) {
            final workout = Workout.fromJson(item);
            if (!ids.add(workout.id)) {
              throw const FormatException('Duplicate workout ID');
            }
            return workout;
          })
          .toList(growable: false);
    },
  );

  Future<Workout> addWorkout(String userId, Workout workout) =>
      _write('POST', userId, workout);

  Future<Workout> updateWorkout(String userId, Workout workout) =>
      _write('PUT', userId, workout, id: workout.id);

  Future<Workout> _write(
    String method,
    String userId,
    Workout workout, {
    String? id,
  }) => _request(
    method,
    userId,
    id: id,
    workout: workout,
    decode: (response) {
      final confirmed = Workout.fromJson(_json(response));
      if (confirmed.id != workout.id) {
        throw const FormatException('Unexpected workout ID');
      }
      return confirmed;
    },
  );

  Future<void> deleteWorkout(String userId, String id) =>
      _request<void>('DELETE', userId, id: id, decode: (_) {});

  Object? _json(http.Response response) {
    if (response.statusCode == 204) {
      throw const FormatException('Expected a JSON response body');
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<T> _request<T>(
    String method,
    String userId, {
    required T Function(http.Response) decode,
    String? id,
    Workout? workout,
  }) async {
    try {
      // The existing Secure Storage IDs use padded base64url.
      if (userId.length > 128 ||
          !Workout.isValidId(userId.replaceFirst(_userIdPadding, '')) ||
          (id != null && !Workout.isValidId(id)) ||
          (workout != null && !Workout.isValidId(workout.id))) {
        throw const WorkoutFailure(WorkoutFailureKind.invalidRequest);
      }
      final uri = _baseUrl.replace(
        pathSegments: [
          ..._baseUrl.pathSegments.where((segment) => segment.isNotEmpty),
          'api',
          'users',
          userId,
          'workouts',
          ?id,
        ],
      );
      final abort = Completer<void>();
      final request =
          http.AbortableRequest(method, uri, abortTrigger: abort.future)
            ..followRedirects = false
            ..headers['Accept'] = 'application/json';
      if (workout != null) {
        request.headers['Content-Type'] = 'application/json; charset=utf-8';
        request.body = jsonEncode(workout.toJson());
      }
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(
            _timeout,
            onTimeout: () {
              abort.complete();
              throw TimeoutException('Workout request', _timeout);
            },
          );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw _statusFailure(response.statusCode);
      }
      return decode(response);
    } on TimeoutException {
      throw const WorkoutFailure(WorkoutFailureKind.timeout);
    } on http.ClientException {
      throw const WorkoutFailure(WorkoutFailureKind.transport);
    } on IOException {
      throw const WorkoutFailure(WorkoutFailureKind.transport);
    } on FormatException {
      throw const WorkoutFailure(WorkoutFailureKind.invalidData);
    }
  }

  WorkoutFailure _statusFailure(int status) => WorkoutFailure(switch (status) {
    400 => WorkoutFailureKind.invalidRequest,
    401 => WorkoutFailureKind.unauthorized,
    403 => WorkoutFailureKind.forbidden,
    404 => WorkoutFailureKind.notFound,
    408 => WorkoutFailureKind.timeout,
    409 => WorkoutFailureKind.conflict,
    429 => WorkoutFailureKind.rateLimited,
    >= 500 && < 600 => WorkoutFailureKind.server,
    _ => WorkoutFailureKind.unexpectedStatus,
  }, status: status);

  void close() => _client.close();
}
