import 'package:lab_02/domain/models/workout.dart';

enum WorkoutSource { local, server, cache, legacy }

class WorkoutCollection {
  const WorkoutCollection(
    this.workouts, {
    this.source = WorkoutSource.local,
    this.syncedAt,
    this.warning,
  });

  final List<Workout> workouts;
  final WorkoutSource source;
  final DateTime? syncedAt;
  final String? warning;
}
