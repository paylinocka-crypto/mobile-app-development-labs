import 'package:lab_02/domain/models/workout.dart';

class WorkoutSnapshot {
  const WorkoutSnapshot(this.workouts, this.syncedAt);

  final List<Workout> workouts;
  final DateTime syncedAt;
}

abstract interface class WorkoutCache {
  Future<WorkoutSnapshot?> read(String userId);
  Future<void> replace(String userId, WorkoutSnapshot snapshot);
  Future<bool> applyMutation(String userId, String id, Workout? workout);
}
