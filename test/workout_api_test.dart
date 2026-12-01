import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/domain/models/workout_failure.dart';

import 'support/workout_api_fixture.dart';

void main() {
  const workout = Workout(id: 'run_42', title: 'Біг', reason: 'Розминка');

  test('GET constructs the URL and decodes a UTF-8 array', () async {
    final api = mockWorkoutApi((request) async {
      expect(request.url.path, '/demo/api/users/demo-1==/workouts');
      expect(request.method, 'GET');
      expect(request.headers['Accept'], 'application/json');
      return http.Response.bytes(
        utf8.encode(jsonEncode([workout.toJson()])),
        200,
      );
    });
    expect(
      (await api.getWorkouts('demo-1==')).single.toJson(),
      workout.toJson(),
    );
  });

  test('GET supports an empty collection', () async {
    final api = mockWorkoutApi((_) async => http.Response('[]', 200));
    expect(await api.getWorkouts('demo'), isEmpty);
  });

  test(
    'POST, PUT and DELETE use their request and response contracts',
    () async {
      final methods = <String>[];
      final api = mockWorkoutApi((request) async {
        methods.add(request.method);
        final suffix = request.method == 'POST' ? '' : '/run_42';
        expect(request.url.path, '/demo/api/users/demo/workouts$suffix');
        if (request.method == 'DELETE') return http.Response('', 204);
        expect(
          request.headers['Content-Type'],
          'application/json; charset=utf-8',
        );
        expect(jsonDecode(utf8.decode(request.bodyBytes)), workout.toJson());
        return http.Response.bytes(
          utf8.encode(jsonEncode(workout.toJson())),
          request.method == 'POST' ? 201 : 200,
        );
      });
      expect((await api.addWorkout('demo', workout)).id, workout.id);
      expect((await api.updateWorkout('demo', workout)).id, workout.id);
      await api.deleteWorkout('demo', workout.id);
      expect(methods, ['POST', 'PUT', 'DELETE']);
    },
  );

  const statuses = {
    400: WorkoutFailureKind.invalidRequest,
    401: WorkoutFailureKind.unauthorized,
    403: WorkoutFailureKind.forbidden,
    404: WorkoutFailureKind.notFound,
    408: WorkoutFailureKind.timeout,
    409: WorkoutFailureKind.conflict,
    429: WorkoutFailureKind.rateLimited,
    500: WorkoutFailureKind.server,
    503: WorkoutFailureKind.server,
    418: WorkoutFailureKind.unexpectedStatus,
    302: WorkoutFailureKind.unexpectedStatus,
  };
  for (final entry in statuses.entries) {
    test('HTTP ${entry.key} maps to an application failure', () async {
      final api = mockWorkoutApi((request) async {
        expect(request.followRedirects, isFalse);
        return http.Response('irrelevant', entry.key);
      });
      await expectLater(
        api.getWorkouts('demo'),
        failsWith(entry.value, entry.key),
      );
    });
  }

  test('invalid JSON and invalid collections are rejected', () async {
    final valid = workout.toJson();
    for (final body in [
      '{',
      'null',
      '{}',
      '[{}]',
      jsonEncode([valid, valid]),
    ]) {
      final api = mockWorkoutApi(
        (_) async => http.Response.bytes(utf8.encode(body), 200),
      );
      await expectLater(
        api.getWorkouts('demo'),
        failsWith(WorkoutFailureKind.invalidData),
      );
    }
  });

  test('write rejects an unexpected confirmation ID', () async {
    final api = mockWorkoutApi(
      (_) async => http.Response.bytes(
        utf8.encode(jsonEncode({...workout.toJson(), 'id': 'another'})),
        201,
      ),
    );
    await expectLater(
      api.addWorkout('demo', workout),
      failsWith(WorkoutFailureKind.invalidData),
    );
  });

  test('timeout returns promptly without retrying a write', () async {
    var calls = 0;
    final response = Completer<http.Response>();
    final api = mockWorkoutApi((_) {
      calls++;
      return response.future;
    }, timeout: Duration.zero);
    await expectLater(
      api.addWorkout('demo', workout),
      failsWith(WorkoutFailureKind.timeout),
    );
    expect(calls, 1);
    response.complete(http.Response('', 204));
  });

  test('client and socket failures become transport failures', () async {
    for (final error in [
      http.ClientException('offline'),
      const SocketException('offline'),
    ]) {
      final api = mockWorkoutApi((_) async => throw error);
      await expectLater(
        api.getWorkouts('demo'),
        failsWith(WorkoutFailureKind.transport),
      );
    }
  });
}
