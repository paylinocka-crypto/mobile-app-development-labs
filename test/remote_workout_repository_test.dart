import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/data/remote_workout_repository.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/domain/models/workout_collection.dart';
import 'package:lab_02/domain/models/workout_failure.dart';

import 'support/workout_cache_fixture.dart';
import 'support/workout_server_fixture.dart';

void main() {
  const workout = Workout(id: 'run', title: 'Біг', reason: 'Розминка');
  late WorkoutServerFixture server;

  setUp(() {
    server = WorkoutServerFixture();
    server.workouts['user-a'] = {workout.id: workout};
  });

  test(
    'server retrieval populates isolated cache that survives reopening',
    () async {
      final path = await temporaryWorkoutDb();
      final cache = openWorkoutCache(path);
      final repository = RemoteWorkoutRepository(server.api(), cache);
      final online = await repository.loadWorkouts('user-a');
      expect(online.source, WorkoutSource.server);
      expect(online.workouts.single.id, workout.id);
      expect((await cache.read('user-a'))!.syncedAt, online.syncedAt);
      await cache.close();

      server.offline = true;
      final reopened = RemoteWorkoutRepository(
        server.api(),
        openWorkoutCache(path),
      );
      final offline = await reopened.loadWorkouts('user-a');
      expect(offline.source, WorkoutSource.cache);
      expect(offline.syncedAt, online.syncedAt);
      expect(offline.workouts.single.toJson(), workout.toJson());
      await expectLater(
        reopened.loadWorkouts('user-b'),
        throwsA(isA<WorkoutFailure>()),
      );
    },
  );

  test('HTTP 500 or malformed responses preserve last valid data', () async {
    final cache = openWorkoutCache(await temporaryWorkoutDb());
    final repository = RemoteWorkoutRepository(server.api(), cache);
    final initial = await repository.loadWorkouts('user-a');
    server.status = 500;
    expect(
      (await repository.loadWorkouts('user-a')).source,
      WorkoutSource.cache,
    );
    server.status = null;
    server.getBody = '[{"id":"new","title":"Walk","reason":"Warm up"},{}]';
    final fallback = await repository.loadWorkouts('user-a');
    expect(fallback.source, WorkoutSource.cache);
    expect(fallback.workouts.single.id, workout.id);
    expect((await cache.read('user-a'))!.syncedAt, initial.syncedAt);
  });

  test(
    'empty synchronized cache is usable but access errors stay visible',
    () async {
      final cache = openWorkoutCache(await temporaryWorkoutDb());
      final repository = RemoteWorkoutRepository(server.api(), cache);
      expect(await repository.getWorkouts('user-b'), isEmpty);
      server.offline = true;
      final offline = await repository.loadWorkouts('user-b');
      expect(offline.source, WorkoutSource.cache);
      expect(offline.workouts, isEmpty);
      server.offline = false;
      for (final status in [401, 403]) {
        server.status = status;
        await expectLater(
          repository.loadWorkouts('user-b'),
          throwsA(
            isA<WorkoutFailure>().having((e) => e.status, 'status', status),
          ),
        );
      }
    },
  );

  test(
    'confirmed CRUD updates cache, while failed writes preserve it',
    () async {
      final cache = openWorkoutCache(await temporaryWorkoutDb());
      final repository = RemoteWorkoutRepository(server.api(), cache);
      await repository.addWorkout('user-b', workout);
      expect((await cache.read('user-b'))!.workouts.single.id, workout.id);
      final edited = workout.copyWith(title: 'Ходьба');
      await repository.updateWorkout('user-b', edited);
      expect((await cache.read('user-b'))!.workouts.single.title, edited.title);
      server.offline = true;
      await expectLater(
        repository.deleteWorkout('user-b', workout.id),
        throwsA(isA<WorkoutFailure>()),
      );
      expect(
        (await repository.getWorkouts('user-b')).single.title,
        edited.title,
      );
      server.offline = false;
      await repository.deleteWorkout('user-b', workout.id);
      expect((await cache.read('user-b'))!.workouts, isEmpty);
      expect(
        server.workouts['user-a']!.values.single.toJson(),
        workout.toJson(),
      );
    },
  );

  test(
    'a successful response survives failed cache persistence with warning',
    () async {
      final repository = RemoteWorkoutRepository(server.api(), BrokenCache());
      final serverData = await repository.loadWorkouts('user-a');
      expect(serverData.source, WorkoutSource.server);
      expect(serverData.workouts.single.id, workout.id);
      expect(serverData.warning, isNotEmpty);
      await repository.deleteWorkout('user-a', workout.id);
      expect(server.workouts['user-a'], isEmpty);
      server.offline = true;
      await expectLater(
        repository.loadWorkouts('user-a'),
        throwsA(isA<WorkoutSyncFailure>()),
      );
    },
  );

  test('same-user refresh cannot race a confirmed cache update', () async {
    final cache = openWorkoutCache(await temporaryWorkoutDb());
    final repository = RemoteWorkoutRepository(server.api(), cache);
    final first = repository.loadWorkouts('user-a');
    final updated = repository.updateWorkout(
      'user-a',
      workout.copyWith(title: 'New'),
    );
    final second = repository.loadWorkouts('user-a');
    expect((await first).workouts.single.title, 'Біг');
    await updated;
    expect((await second).workouts.single.title, 'New');
    expect((await cache.read('user-a'))!.workouts.single.title, 'New');
  });
}
