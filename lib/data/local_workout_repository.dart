import 'dart:convert';

import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/domain/repositories/workout_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalWorkoutRepository implements WorkoutRepository {
  LocalWorkoutRepository({SharedPreferencesAsync? preferences})
    : _prefs = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  String _key(String userId) => 'workouts_$userId';

  @override
  Future<List<Workout>> getWorkouts(String userId) async {
    final stored = await _prefs.getString(_key(userId));

    if (stored == null) {
      return [];
    }

    final Object? decoded = jsonDecode(stored);
    if (decoded is! List<Object?>) {
      throw const FormatException('Invalid local workout list');
    }
    return decoded.map((item) {
      if (item case {
        'id': final String id,
        'title': final String title,
        'reason': final String reason,
      }) {
        return Workout(id: id, title: title, reason: reason);
      }
      throw const FormatException('Invalid local workout fields');
    }).toList();
  }

  Future<void> _save(String userId, List<Workout> workouts) async {
    final data = workouts.map((workout) => workout.toJson()).toList();
    await _prefs.setString(_key(userId), jsonEncode(data));
  }

  @override
  Future<void> addWorkout(String userId, Workout workout) async {
    final workouts = await getWorkouts(userId);

    if (workouts.any((item) => item.id == workout.id)) {
      throw StateError('Тренування з таким ID уже існує');
    }

    workouts.add(workout);
    await _save(userId, workouts);
  }

  @override
  Future<void> updateWorkout(String userId, Workout workout) async {
    final workouts = await getWorkouts(userId);
    final index = workouts.indexWhere((item) => item.id == workout.id);

    if (index == -1) {
      throw StateError('Тренування не знайдено');
    }

    workouts[index] = workout;
    await _save(userId, workouts);
  }

  @override
  Future<void> deleteWorkout(String userId, String workoutId) async {
    final workouts = await getWorkouts(userId);
    workouts.removeWhere((item) => item.id == workoutId);
    await _save(userId, workouts);
  }
}
