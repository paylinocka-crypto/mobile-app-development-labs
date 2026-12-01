import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab_02/data/workout_api.dart';
import 'package:lab_02/domain/models/workout_failure.dart';

WorkoutApi mockWorkoutApi(
  Future<http.Response> Function(http.Request) handler, {
  Duration timeout = const Duration(seconds: 5),
}) {
  final api = WorkoutApi(
    baseUrl: Uri.parse('https://example.test/demo/'),
    client: MockClient(handler),
    timeout: timeout,
  );
  addTearDown(api.close);
  return api;
}

Matcher failsWith(WorkoutFailureKind kind, [int? status]) => throwsA(
  isA<WorkoutFailure>()
      .having((error) => error.kind, 'kind', kind)
      .having((error) => error.status, 'status', status),
);
