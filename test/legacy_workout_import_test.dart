import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/data/legacy_workout_import.dart';
import 'package:lab_02/data/local_workout_repository.dart';
import 'package:lab_02/data/remote_workout_repository.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/domain/models/workout_collection.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support/workout_cache_fixture.dart';
import 'support/workout_server_fixture.dart';

void main() {
  const first = Workout(id: 'first', title: 'Біг', reason: 'Розминка');
  const second = Workout(id: 'second', title: 'Йога', reason: 'Гнучкість');
  late LocalWorkoutRepository legacy;
  late SharedPreferencesAsync prefs;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    prefs = SharedPreferencesAsync();
    legacy = LocalWorkoutRepository(preferences: prefs);
  });

  test(
    'migration retries safely after partial upload without hiding originals',
    () async {
      await legacy.addWorkout('a', first);
      await legacy.addWorkout('a', second);
      await legacy.addWorkout('b', second);
      final cache = openWorkoutCache(await temporaryWorkoutDb());
      final server = WorkoutServerFixture()..failPostId = second.id;
      final api = server.api();
      final repository = RemoteWorkoutRepository(
        api,
        cache,
        legacy: LegacyWorkoutImport(legacy, api, prefs: prefs),
      );

      final interrupted = await repository.loadWorkouts('a');
      expect(interrupted.source, WorkoutSource.legacy);
      expect(interrupted.workouts.map((item) => item.id), ['first', 'second']);
      expect(server.workouts['a']!.keys, ['first']);
      expect(server.workouts['b'], isNull);
      expect(await cache.read('a'), isNull);

      server.failPostId = null;
      final synced = await repository.loadWorkouts('a');
      expect(synced.source, WorkoutSource.server);
      expect(synced.workouts.map((item) => item.id), ['first', 'second']);
      expect(
        server.requests.where((request) => request == 'POST a'),
        hasLength(3),
      );

      await repository.deleteWorkout('a', first.id);
      final reopenedApi = server.api();
      final reopened = RemoteWorkoutRepository(
        reopenedApi,
        cache,
        legacy: LegacyWorkoutImport(legacy, reopenedApi, prefs: prefs),
      );
      expect((await reopened.getWorkouts('a')).single.id, second.id);
      expect(await legacy.getWorkouts('a'), hasLength(2));
    },
  );

  test(
    'existing server records take precedence and legacy is preserved offline',
    () async {
      await legacy.addWorkout('a', first);
      final server = WorkoutServerFixture()..offline = true;
      final edited = first.copyWith(title: 'Назва на сервері');
      server.workouts['a'] = {first.id: edited};
      final api = server.api();
      final repository = RemoteWorkoutRepository(
        api,
        openWorkoutCache(await temporaryWorkoutDb()),
        legacy: LegacyWorkoutImport(legacy, api, prefs: prefs),
      );
      final offline = await repository.loadWorkouts('a');
      expect(offline.source, WorkoutSource.legacy);
      expect(offline.workouts.single.title, first.title);
      server.offline = false;
      expect((await repository.getWorkouts('a')).single.title, edited.title);
      expect(server.requests, isNot(contains('POST a')));
      expect((await legacy.getWorkouts('a')).single.title, first.title);
    },
  );
}
