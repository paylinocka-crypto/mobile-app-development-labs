import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/domain/models/app_user.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/domain/repositories/auth_repository.dart';
import 'package:lab_02/domain/repositories/workout_repository.dart';
import 'package:lab_02/main.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.currentUser});

  AppUser? currentUser;

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    return AppUser(id: 'new-user', name: name, email: email);
  }

  @override
  Future<AppUser?> signIn({
    required String email,
    required String password,
  }) async {
    return null;
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    return currentUser;
  }

  @override
  Future<void> signOut() async {
    currentUser = null;
  }
}

class FakeWorkoutRepository implements WorkoutRepository {
  @override
  Future<List<Workout>> getWorkouts(String userId) async {
    return <Workout>[];
  }

  @override
  Future<void> addWorkout(String userId, Workout workout) async {}

  @override
  Future<void> updateWorkout(String userId, Workout workout) async {}

  @override
  Future<void> deleteWorkout(String userId, String workoutId) async {}
}

Future<void> openApp(WidgetTester tester, FakeAuthRepository auth) async {
  await tester.pumpWidget(
    SmartFitApp(
      authRepository: auth,
      workoutRepository: FakeWorkoutRepository(),
    ),
  );

  await tester.pumpAndSettle();
}

Future<void> navigateTo(WidgetTester tester, String route) async {
  final navigator = tester.state<NavigatorState>(find.byType(Navigator));

  navigator.pushNamed(route);
  await tester.pumpAndSettle();
}
