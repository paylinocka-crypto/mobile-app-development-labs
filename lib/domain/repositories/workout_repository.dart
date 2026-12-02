import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/domain/models/workout_collection.dart';

abstract class WorkoutRepository {
  Future<List<Workout>> getWorkouts(String userId);

  Future<void> addWorkout(String userId, Workout workout);

  Future<void> updateWorkout(String userId, Workout workout);

  Future<void> deleteWorkout(String userId, String workoutId);
}

/// Optional source metadata for repositories that synchronize with a server.
abstract interface class SynchronizedWorkoutRepository
    implements WorkoutRepository {
  Future<WorkoutCollection> loadWorkouts(String userId);
}
