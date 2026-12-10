import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/domain/repositories/workout_repository.dart';
import 'package:lab_02/logic/workouts/workout_cubit.dart';
import 'package:lab_02/widgets/workout_manager.dart';

class FakeWorkoutRepository implements WorkoutRepository {
  final Map<String, List<Workout>> _storage = {};

  @override
  Future<List<Workout>> getWorkouts(String userId) async {
    return List<Workout>.of(_storage[userId] ?? <Workout>[]);
  }

  @override
  Future<void> addWorkout(String userId, Workout workout) async {
    _storage.putIfAbsent(userId, () => []).add(workout);
  }

  @override
  Future<void> updateWorkout(String userId, Workout workout) async {
    final workouts = _storage[userId]!;
    final index = workouts.indexWhere((item) => item.id == workout.id);

    if (index == -1) {
      throw StateError('Тренування не знайдено');
    }

    workouts[index] = workout;
  }

  @override
  Future<void> deleteWorkout(String userId, String workoutId) async {
    _storage[userId]?.removeWhere((item) => item.id == workoutId);
  }
}

Future<void> openManager(
  WidgetTester tester,
  FakeWorkoutRepository repository,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: BlocProvider(
          create: (_) => WorkoutCubit(repository)..selectUser('user-1'),
          child: const SingleChildScrollView(child: WorkoutManager()),
        ),
      ),
    ),
  );

  await tester.pumpAndSettle();
}
