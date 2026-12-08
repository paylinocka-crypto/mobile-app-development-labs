import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/domain/models/workout_collection.dart';
import 'package:lab_02/domain/models/workout_failure.dart';
import 'package:lab_02/domain/repositories/workout_repository.dart';
import 'package:lab_02/logic/workouts/workout_cubit.dart';
import 'package:lab_02/widgets/workout_manager.dart';

void main() {
  const online = Workout(id: 'cloud', title: 'З сервера', reason: 'Опис');
  const cached = Workout(id: 'saved', title: 'З SQLite', reason: 'Опис');

  testWidgets(
    'loading, error, retry, cache and refresh render the right state',
    (tester) async {
      final repo = ControlledWorkouts();
      await openManager(tester, repo, 'a');
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(repo.requests.single.$1, 'a');
      await openManager(tester, repo, 'a');
      expect(repo.requests, hasLength(1));

      repo.next.completeError(
        const WorkoutFailure(WorkoutFailureKind.transport),
      );
      await tester.pumpAndSettle();
      expect(find.text('Немає зв’язку з сервером.'), findsOneWidget);
      await tester.tap(find.text('Спробувати ще раз'));
      await tester.pump();
      repo.next.complete(
        const WorkoutCollection([cached], source: WorkoutSource.cache),
      );
      await tester.pumpAndSettle();
      expect(find.text(cached.title), findsOneWidget);
      expect(find.text('Показано збережену копію тренувань.'), findsOneWidget);

      await tester.tap(find.byTooltip('Оновити тренування'));
      await tester.pump();
      repo.next.complete(
        const WorkoutCollection([online], source: WorkoutSource.server),
      );
      await tester.pumpAndSettle();
      expect(find.text(online.title), findsOneWidget);
      expect(find.text(cached.title), findsNothing);
      expect(repo.requests, hasLength(3));
    },
  );

  testWidgets('cached empty collection is a valid result', (tester) async {
    final repo = ControlledWorkouts();
    await openManager(tester, repo, 'a');
    repo.next.complete(
      const WorkoutCollection([], source: WorkoutSource.cache),
    );
    await tester.pumpAndSettle();
    expect(find.text('Показано збережену копію тренувань.'), findsOneWidget);
    expect(find.text('Тренувань поки немає'), findsOneWidget);
    expect(find.text('Спробувати ще раз'), findsNothing);
  });

  testWidgets('old results are ignored after account change and disposal', (
    tester,
  ) async {
    final repo = ControlledWorkouts();
    await openManager(tester, repo, 'a');
    final previous = repo.next;
    await openManager(tester, repo, 'b');
    repo.next.complete(const WorkoutCollection([online]));
    previous.complete(const WorkoutCollection([cached]));
    await tester.pumpAndSettle();
    expect(find.text(cached.title), findsNothing);
    expect(find.text(online.title), findsOneWidget);
    expect(repo.requests.map((request) => request.$1), ['a', 'b']);

    final replacement = ControlledWorkouts();
    await openManager(tester, replacement, 'b');
    expect(find.text(online.title), findsNothing);
    await tester.pumpWidget(const SizedBox());
    replacement.next.complete(const WorkoutCollection([cached]));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

Future<void> openManager(
  WidgetTester tester,
  WorkoutRepository repository,
  String userId,
) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: BlocProvider(
        key: ValueKey((repository, userId)),
        create: (_) => WorkoutCubit(repository)..selectUser(userId),
        child: const WorkoutManager(),
      ),
    ),
  ),
);

class ControlledWorkouts implements SynchronizedWorkoutRepository {
  final requests = <(String, Completer<WorkoutCollection>)>[];
  Completer<WorkoutCollection> get next => requests.last.$2;

  @override
  Future<WorkoutCollection> loadWorkouts(String userId) {
    final result = Completer<WorkoutCollection>();
    requests.add((userId, result));
    return result.future;
  }

  @override
  Future<List<Workout>> getWorkouts(String userId) async =>
      (await loadWorkouts(userId)).workouts;

  @override
  Future<void> addWorkout(String userId, Workout workout) async {}

  @override
  Future<void> updateWorkout(String userId, Workout workout) async {}

  @override
  Future<void> deleteWorkout(String userId, String workoutId) async {}
}
