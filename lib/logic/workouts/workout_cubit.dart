import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/domain/models/workout_collection.dart';
import 'package:lab_02/domain/models/workout_failure.dart';
import 'package:lab_02/domain/repositories/workout_repository.dart';
import 'package:lab_02/logic/workouts/workout_state.dart';

class WorkoutCubit extends Cubit<WorkoutState> {
  WorkoutCubit(this._repository) : super(const WorkoutState.initial());

  final WorkoutRepository _repository;
  String? _userId;
  int _session = 0;
  int _request = 0;

  int get session => _session;

  Future<void> selectUser(String? userId) async {
    if (isClosed || _userId == userId) return;
    _userId = userId;
    _session++;
    if (userId == null) {
      emit(const WorkoutState.initial());
    } else {
      await _load(userId);
    }
  }

  Future<void> refresh() async {
    final userId = _userId;
    if (isClosed || userId == null || state.writing) return;
    await _load(userId);
  }

  Future<void> add({required String title, required String reason}) => _write(
    (userId) => _repository.addWorkout(
      userId,
      Workout(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        title: title,
        reason: reason,
      ),
    ),
    'Не вдалося зберегти тренування.',
  );

  Future<void> edit(
    Workout workout, {
    required String title,
    required String reason,
  }) => _write(
    (userId) => _repository.updateWorkout(
      userId,
      workout.copyWith(title: title, reason: reason),
    ),
    'Не вдалося зберегти тренування.',
  );

  Future<void> delete(String id) => _write(
    (userId) => _repository.deleteWorkout(userId, id),
    'Не вдалося видалити тренування.',
  );

  Future<void> _load(String userId) async {
    final owner = _session;
    final request = ++_request;
    emit(const WorkoutState.loading());
    try {
      final repository = _repository;
      final collection = repository is SynchronizedWorkoutRepository
          ? await repository.loadWorkouts(userId)
          : WorkoutCollection(await repository.getWorkouts(userId));
      if (_current(owner) && request == _request) {
        emit(WorkoutState.loaded(collection));
      }
    } catch (error) {
      if (_current(owner) && request == _request) {
        emit(
          WorkoutState.failed(
            _message(error, 'Не вдалося завантажити тренування.'),
          ),
        );
      }
    }
  }

  Future<void> _write(
    Future<void> Function(String userId) operation,
    String fallback,
  ) async {
    final userId = _userId;
    if (isClosed || userId == null || !state.canWrite) return;
    final owner = _session;
    final previous = state;
    emit(WorkoutState.write(previous, writing: true));
    try {
      await operation(userId);
    } catch (error) {
      if (_current(owner)) {
        emit(
          WorkoutState.write(
            previous,
            writing: false,
            writeError: _message(error, fallback),
          ),
        );
      }
      return;
    }
    if (_current(owner)) await _load(userId);
  }

  bool _current(int owner) => !isClosed && _session == owner;
}

String _message(Object error, String fallback) => switch (error) {
  WorkoutFailure(:final message) => message,
  WorkoutSyncFailure(:final message) => message,
  _ => fallback,
};
