import 'dart:async';

import 'package:lab_02/data/legacy_workout_import.dart';
import 'package:lab_02/data/workout_api.dart';
import 'package:lab_02/data/workout_cache.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:lab_02/domain/models/workout_collection.dart';
import 'package:lab_02/domain/models/workout_failure.dart';
import 'package:lab_02/domain/repositories/workout_repository.dart';

class RemoteWorkoutRepository implements SynchronizedWorkoutRepository {
  RemoteWorkoutRepository(this._api, this._cache, {this._legacy});

  final WorkoutApi _api;
  final WorkoutCache _cache;
  final LegacyWorkoutImport? _legacy;
  final _pending = <String, Future<void>>{};
  final _stale = <String>{};

  Future<void> drain() async {
    await Future.wait(_pending.values.toList());
  }

  static const _unsaved = 'Не вдалося зберегти резервну копію тренувань.';
  static const _outdated =
      'Зміни прийнято сервером. Копія може бути застарілою.';

  @override
  Future<List<Workout>> getWorkouts(String userId) async =>
      (await loadWorkouts(userId)).workouts;

  @override
  Future<WorkoutCollection> loadWorkouts(String userId) => _serial(
    userId,
    () async {
      try {
        var workouts = await _api.getWorkouts(userId);
        final legacy = await _legacy?.pending(userId) ?? [];
        if (legacy.isNotEmpty) {
          workouts = await _legacy!.upload(userId, legacy, workouts);
        }
        final time = DateTime.now().toUtc();
        final saved = await _persist(userId, WorkoutSnapshot(workouts, time));
        return WorkoutCollection(
          workouts,
          source: WorkoutSource.server,
          syncedAt: time,
          warning: saved ? null : _unsaved,
        );
      } on WorkoutFailure catch (error) {
        if (!error.canUseCache) rethrow;
        final cached = await _fallback(userId);
        if (cached != null) return cached;
        if (_stale.contains(userId)) throw WorkoutSyncFailure(error, _outdated);
        rethrow;
      }
    },
  );

  Future<WorkoutCollection?> _fallback(String userId) async {
    final cache = await _cache.read(userId).onError<Exception>((_, _) => null);
    if (cache != null) {
      return WorkoutCollection(
        cache.workouts,
        syncedAt: cache.syncedAt,
        source: WorkoutSource.cache,
        warning: _stale.contains(userId) ? _outdated : null,
      );
    }
    final pending = await _legacy?.pending(userId);
    if (pending == null || pending.isEmpty) return null;
    return WorkoutCollection(pending, source: WorkoutSource.legacy);
  }

  Future<bool> _persist(String userId, WorkoutSnapshot snapshot) async {
    try {
      await _cache.replace(userId, snapshot);
      _stale.remove(userId);
      return true;
    } on Exception {
      return false;
    }
  }

  @override
  Future<void> addWorkout(String userId, Workout workout) =>
      _mutate(userId, workout.id, () => _api.addWorkout(userId, workout));

  @override
  Future<void> updateWorkout(String userId, Workout workout) =>
      _mutate(userId, workout.id, () => _api.updateWorkout(userId, workout));

  @override
  Future<void> deleteWorkout(String userId, String id) =>
      _mutate(userId, id, () async {
        await _api.deleteWorkout(userId, id);
        return null;
      });

  Future<void> _mutate(
    String userId,
    String id,
    Future<Workout?> Function() send,
  ) => _serial(userId, () async {
    final legacy = await _legacy?.pending(userId) ?? [];
    if (legacy.isNotEmpty) {
      final online = await _api.getWorkouts(userId);
      final merged = await _legacy!.upload(userId, legacy, online);
      await _persist(userId, WorkoutSnapshot(merged, DateTime.now().toUtc()));
    }
    final confirmed = await send();
    try {
      if (!_stale.contains(userId) &&
          await _cache.applyMutation(userId, id, confirmed)) {
        return;
      }
      final collection = await _api.getWorkouts(userId);
      if (await _persist(
        userId,
        WorkoutSnapshot(collection, DateTime.now().toUtc()),
      )) {
        return;
      }
    } on Exception {
      // The server already confirmed the write. The next read can repair cache.
    }
    _stale.add(userId);
  });

  Future<T> _serial<T>(String userId, Future<T> Function() action) async {
    final previous = _pending[userId];
    final done = Completer<void>();
    _pending[userId] = done.future;
    try {
      await previous;
      return await action();
    } finally {
      done.complete();
      if (identical(_pending[userId], done.future)) _pending.remove(userId);
    }
  }
}
