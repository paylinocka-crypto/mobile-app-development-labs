import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/data/workout_cache.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'support/workout_cache_fixture.dart';

void main() {
  final firstSync = DateTime.utc(2026);
  final nextSync = DateTime.utc(2026, 1, 2);
  const workout = Workout(id: 'a', title: 'Біг', reason: 'Розминка');
  const another = Workout(id: 'b', title: 'Йога', reason: 'Гнучкість');

  test(
    'missing and empty snapshots remain distinct across reopening',
    () async {
      final path = await temporaryWorkoutDb();
      final cache = openWorkoutCache(path);
      expect(await cache.read('none'), isNull);
      await cache.replace('empty', WorkoutSnapshot([], firstSync));
      await cache.replace('full', WorkoutSnapshot([workout], nextSync));
      await cache.close();
      final reopened = openWorkoutCache(path);
      expect(await reopened.read('none'), isNull);
      final empty = (await reopened.read('empty'))!;
      expect(empty.workouts, isEmpty);
      expect(empty.syncedAt, firstSync);
      final full = (await reopened.read('full'))!;
      expect(full.workouts.single.toJson(), workout.toJson());
      expect(full.syncedAt, nextSync);
    },
  );

  test('an invalid replacement rolls back rows and sync timestamp', () async {
    final cache = openWorkoutCache(await temporaryWorkoutDb());
    await cache.replace('a', WorkoutSnapshot([workout], firstSync));
    await cache.replace('b', WorkoutSnapshot([another], firstSync));
    await expectLater(
      cache.replace('a', WorkoutSnapshot([another, another], nextSync)),
      throwsA(isA<DatabaseException>()),
    );
    expect((await cache.read('a'))!.workouts.single.id, 'a');
    expect((await cache.read('a'))!.syncedAt, firstSync);
    await cache.replace('a', WorkoutSnapshot([another], nextSync));
    expect((await cache.read('a'))!.workouts.single.id, 'b');
    expect((await cache.read('a'))!.syncedAt, nextSync);
    expect((await cache.read('b'))!.syncedAt, firstSync);
  });

  test('confirmed mutations modify only an existing snapshot', () async {
    final cache = openWorkoutCache(await temporaryWorkoutDb());
    expect(await cache.applyMutation('a', 'a', workout), isFalse);
    expect(await cache.read('a'), isNull);
    await cache.replace('a', WorkoutSnapshot([], firstSync));
    await cache.replace('b', WorkoutSnapshot([workout], firstSync));
    expect(await cache.applyMutation('a', 'a', workout), isTrue);
    final edited = workout.copyWith(title: 'Ходьба');
    await cache.applyMutation('a', 'a', edited);
    expect((await cache.read('a'))!.workouts.single.title, 'Ходьба');
    expect((await cache.read('a'))!.syncedAt, firstSync);
    await cache.applyMutation('a', 'a', null);
    expect((await cache.read('a'))!.workouts, isEmpty);
    expect((await cache.read('b'))!.workouts.single.title, 'Біг');
  });
}
