import 'package:lab_02/data/workout_api.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/domain/models/workout_failure.dart';
import 'package:lab_02/domain/repositories/workout_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LegacyWorkoutImport {
  LegacyWorkoutImport(this._legacy, this._api, {SharedPreferencesAsync? prefs})
    : _prefs = prefs ?? SharedPreferencesAsync();

  final WorkoutRepository _legacy;
  final WorkoutApi _api;
  final SharedPreferencesAsync _prefs;

  String _key(String userId) => 'workouts_imported_v1_$userId';

  Future<List<Workout>> pending(String userId) async {
    if (await _prefs.getBool(_key(userId)) == true) return [];
    return _legacy.getWorkouts(userId);
  }

  Future<List<Workout>> upload(
    String userId,
    List<Workout> legacy,
    List<Workout> server,
  ) async {
    if (legacy.isEmpty) return server;
    final ids = server.map((workout) => workout.id).toSet();
    for (final workout in legacy) {
      if (!ids.add(workout.id)) continue;
      try {
        await _api.addWorkout(userId, workout);
      } on WorkoutFailure catch (error) {
        if (error.kind != WorkoutFailureKind.conflict) rethrow;
      }
    }
    final confirmed = await _api.getWorkouts(userId);
    final confirmedIds = confirmed.map((workout) => workout.id).toSet();
    if (legacy.any((workout) => !confirmedIds.contains(workout.id))) {
      throw const WorkoutFailure(WorkoutFailureKind.invalidData);
    }
    await _prefs.setBool(_key(userId), true);
    return confirmed;
  }
}
