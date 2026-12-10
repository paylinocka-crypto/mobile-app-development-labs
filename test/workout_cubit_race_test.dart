import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/logic/workouts/workout_cubit.dart';
import 'package:lab_02/logic/workouts/workout_state.dart';

import 'support/workout_manager_fixture.dart';

const _a = Workout(id: 'a', title: 'Профіль A', reason: 'Опис');
const _b = Workout(id: 'b', title: 'Профіль B', reason: 'Опис');

void main() {
  test(
    'latest refresh wins and an older account cannot overwrite it',
    () async {
      final repository = _PendingWorkouts();
      final cubit = WorkoutCubit(repository);
      addTearDown(cubit.close);

      final first = cubit.selectUser('a');
      final second = cubit.refresh();
      repository.reads[1].$2.complete([_b]);
      await second;
      repository.reads[0].$2.complete([_a]);
      await first;
      expect(cubit.state.workouts, [_b]);

      final oldAccount = cubit.refresh();
      final newAccount = cubit.selectUser('b');
      repository.reads[3].$2.complete([]);
      await newAccount;
      repository.reads[2].$2.complete([_a]);
      await oldAccount;
      expect(cubit.state.workouts, isEmpty);
      expect(repository.reads.map((read) => read.$1), ['a', 'a', 'a', 'b']);
    },
  );

  test('a pending write never reloads another account', () async {
    final repository = _PendingWorkouts();
    final cubit = WorkoutCubit(repository);
    addTearDown(cubit.close);
    final initial = cubit.selectUser('a');
    repository.reads.single.$2.complete([_a]);
    await initial;

    final writing = cubit.delete(_a.id);
    await cubit.add(title: 'Інше', reason: 'Опис');
    await cubit.refresh();
    expect(repository.reads, hasLength(1));
    expect(repository.deleted, [('a', 'a')]);
    expect(repository.created, isEmpty);

    final changed = cubit.selectUser('b');
    repository.reads.last.$2.complete([_b]);
    await changed;
    repository.confirmDelete.complete();
    await writing;
    expect(repository.reads, hasLength(2));
    expect(cubit.state.workouts, [_b]);
    await cubit.selectUser(null);
    expect(cubit.state, const WorkoutState.initial());
  });

  test('a late response after close cannot emit', () async {
    final repository = _PendingWorkouts();
    final cubit = WorkoutCubit(repository);
    final loading = cubit.selectUser('a');
    await cubit.close();
    repository.reads.single.$2.completeError(StateError('late failure'));
    await loading;
    expect(cubit.state.phase, WorkoutPhase.loading);
    await cubit.refresh();
    expect(repository.reads, hasLength(1));
  });
}

class _PendingWorkouts extends FakeWorkoutRepository {
  final reads = <(String, Completer<List<Workout>>)>[];
  final deleted = <(String, String)>[];
  final created = <Workout>[];
  final confirmDelete = Completer<void>();

  @override
  Future<List<Workout>> getWorkouts(String userId) {
    final response = Completer<List<Workout>>();
    reads.add((userId, response));
    return response.future;
  }

  @override
  Future<void> deleteWorkout(String userId, String workoutId) {
    deleted.add((userId, workoutId));
    return confirmDelete.future;
  }

  @override
  Future<void> addWorkout(String userId, Workout workout) async {
    created.add(workout);
  }
}
