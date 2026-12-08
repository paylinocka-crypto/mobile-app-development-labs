import 'package:flutter/foundation.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/domain/models/workout_collection.dart';

enum WorkoutPhase { initial, loading, loaded, error }

@immutable
class WorkoutState {
  const WorkoutState.initial()
    : phase = WorkoutPhase.initial,
      workouts = const [],
      source = null,
      syncedAt = null,
      warning = null,
      error = null,
      writeError = null,
      writing = false;

  WorkoutState.loaded(WorkoutCollection collection)
    : phase = WorkoutPhase.loaded,
      workouts = List<Workout>.unmodifiable(collection.workouts),
      source = collection.source,
      syncedAt = collection.syncedAt,
      warning = collection.warning,
      error = null,
      writeError = null,
      writing = false;

  const WorkoutState.loading()
    : phase = WorkoutPhase.loading,
      workouts = const [],
      source = null,
      syncedAt = null,
      warning = null,
      error = null,
      writeError = null,
      writing = false;

  const WorkoutState.failed(String message)
    : phase = WorkoutPhase.error,
      workouts = const [],
      source = null,
      syncedAt = null,
      warning = null,
      error = message,
      writeError = null,
      writing = false;

  WorkoutState.write(
    WorkoutState previous, {
    required this.writing,
    this.writeError,
  }) : phase = previous.phase,
       workouts = previous.workouts,
       source = previous.source,
       syncedAt = previous.syncedAt,
       warning = previous.warning,
       error = previous.error;

  final WorkoutPhase phase;
  final List<Workout> workouts;
  final WorkoutSource? source;
  final DateTime? syncedAt;
  final String? warning;
  final String? error;
  final String? writeError;
  final bool writing;

  bool get canWrite => !writing && phase != WorkoutPhase.loading;

  @override
  bool operator ==(Object other) =>
      other is WorkoutState &&
      phase == other.phase &&
      listEquals(workouts, other.workouts) &&
      source == other.source &&
      syncedAt == other.syncedAt &&
      warning == other.warning &&
      error == other.error &&
      writeError == other.writeError &&
      writing == other.writing;

  @override
  int get hashCode => Object.hash(
    phase,
    Object.hashAll(workouts),
    source,
    syncedAt,
    warning,
    error,
    writeError,
    writing,
  );
}
