import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/domain/models/workout_collection.dart';
import 'package:lab_02/domain/models/workout_failure.dart';
import 'package:lab_02/domain/repositories/workout_repository.dart';
import 'package:lab_02/logic/workouts/workout_cubit.dart';
import 'package:lab_02/logic/workouts/workout_state.dart';

import 'support/workout_manager_fixture.dart';

const _saved = Workout(id: 'run', title: 'Біг', reason: 'Розминка');

void main() {
  test('publishes loading then a defensive cached snapshot', () async {
    final repository = _CacheRepository();
    final cubit = WorkoutCubit(repository);
    addTearDown(cubit.close);
    expect(cubit.state, const WorkoutState.initial());
    final transition = expectLater(
      cubit.stream.map((state) => state.phase),
      emitsInOrder([WorkoutPhase.loading, WorkoutPhase.loaded]),
    );

    await cubit.selectUser('a');
    await transition;
    final snapshot = cubit.state;
    expect(snapshot.source, WorkoutSource.cache);
    expect(snapshot.syncedAt, repository.stamp);
    expect(snapshot.warning, 'Збережені дані');
    repository.workouts.clear();
    expect(snapshot.workouts, [_saved]);
    expect(snapshot.workouts.clear, throwsUnsupportedError);
    expect(
      snapshot,
      WorkoutState.loaded(
        WorkoutCollection(
          const [_saved],
          source: WorkoutSource.cache,
          syncedAt: repository.stamp,
          warning: 'Збережені дані',
        ),
      ),
    );
  });

  test('no cache is an error and retry accepts a valid empty list', () async {
    final repository = _CacheRepository()..unavailable = true;
    final cubit = WorkoutCubit(repository);
    addTearDown(cubit.close);
    final transition = expectLater(
      cubit.stream.map((state) => state.phase),
      emitsInOrder([WorkoutPhase.loading, WorkoutPhase.error]),
    );
    await cubit.selectUser('a');
    await transition;
    expect(cubit.state.error, 'Немає зв’язку з сервером.');
    repository
      ..unavailable = false
      ..workouts.clear();
    await cubit.refresh();
    expect(cubit.state.phase, WorkoutPhase.loaded);
    expect(cubit.state.workouts, isEmpty);
  });

  test('three mutations refresh the list for the selected owner', () async {
    final repository = FakeWorkoutRepository();
    final cubit = WorkoutCubit(repository);
    addTearDown(cubit.close);
    await cubit.selectUser('a');

    await cubit.add(title: 'Біг', reason: 'Розминка');
    final added = cubit.state.workouts.single;
    await cubit.edit(added, title: 'Ходьба', reason: 'Відпочинок');
    final edited = cubit.state.workouts.single;
    expect(edited.id, added.id);
    expect(edited.title, 'Ходьба');
    expect(await repository.getWorkouts('b'), isEmpty);

    await cubit.delete(added.id);
    expect(cubit.state.workouts, isEmpty);
    expect(await repository.getWorkouts('a'), isEmpty);
  });

  test('failed write keeps the last cached list and metadata', () async {
    final cubit = WorkoutCubit(_CacheRepository());
    addTearDown(cubit.close);
    await cubit.selectUser('a');
    final previous = cubit.state;
    final write = cubit.delete(_saved.id);
    expect(cubit.state.writing, isTrue);
    expect(cubit.state.workouts, previous.workouts);
    await write;
    expect(cubit.state.writing, isFalse);
    expect(cubit.state.source, previous.source);
    expect(cubit.state.syncedAt, previous.syncedAt);
    expect(cubit.state.workouts, previous.workouts);
    expect(cubit.state.writeError, 'Немає зв’язку з сервером.');
  });
}

class _CacheRepository extends FakeWorkoutRepository
    implements SynchronizedWorkoutRepository {
  final workouts = <Workout>[_saved];
  final stamp = DateTime.utc(2026);
  bool unavailable = false;

  @override
  Future<WorkoutCollection> loadWorkouts(String userId) async {
    if (unavailable) {
      throw const WorkoutFailure(WorkoutFailureKind.transport);
    }
    return WorkoutCollection(
      workouts,
      source: WorkoutSource.cache,
      syncedAt: stamp,
      warning: 'Збережені дані',
    );
  }

  @override
  Future<void> deleteWorkout(String userId, String workoutId) async {
    throw const WorkoutFailure(WorkoutFailureKind.transport);
  }
}
