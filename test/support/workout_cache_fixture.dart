import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/data/sqlite_workout_cache.dart';
import 'package:lab_02/data/workout_cache.dart';
import 'package:lab_02/domain/models/workout.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<String> temporaryWorkoutDb() async {
  final folder = await Directory.systemTemp.createTemp('smartfit-cache-');
  addTearDown(() => folder.delete(recursive: true));
  return '${folder.path}/workouts.db';
}

SqliteWorkoutCache openWorkoutCache(String path) {
  final cache = SqliteWorkoutCache(
    factory: databaseFactoryFfiNoIsolate,
    path: path,
  );
  addTearDown(cache.close);
  return cache;
}

class BrokenCache implements WorkoutCache {
  @override
  Future<WorkoutSnapshot?> read(String userId) async =>
      throw const FormatException();

  @override
  Future<void> replace(String userId, WorkoutSnapshot snapshot) async =>
      throw const FormatException();

  @override
  Future<bool> applyMutation(
    String userId,
    String id,
    Workout? workout,
  ) async => throw const FormatException();
}
