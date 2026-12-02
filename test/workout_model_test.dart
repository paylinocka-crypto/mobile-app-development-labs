import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/domain/models/workout.dart';

void main() {
  const json = {'id': 'run-42', 'title': 'Біг', 'reason': 'На вулиці'};

  test('valid workout JSON round trips with Unicode', () {
    final workout = Workout.fromJson(jsonDecode(jsonEncode(json)));
    expect(workout.id, 'run-42');
    expect(workout.title, 'Біг');
    expect(workout.reason, 'На вулиці');
    expect(workout.toJson(), json);
  });

  test('workout rejects missing, ill-typed, empty or invalid values', () {
    for (final input in [
      null,
      <Object?>[],
      {'id': 'run-42', 'title': 'Біг'},
      {...json, 'id': null},
      {...json, 'reason': 10},
      {...json, 'title': ' '},
      for (final id in ['', 'bad id', 'bad/id', 'bad\n', 'x' * 129])
        {...json, 'id': id},
    ]) {
      expect(
        () => Workout.fromJson(input),
        throwsFormatException,
        reason: '$input',
      );
    }
  });
}
