import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:lab_02/data/legacy_workout_import.dart';
import 'package:lab_02/data/local_workout_repository.dart';
import 'package:lab_02/data/remote_workout_repository.dart';
import 'package:lab_02/data/sqlite_workout_cache.dart';
import 'package:lab_02/data/workout_api.dart';
import 'package:lab_02/data/workout_api_config.dart';

class WorkoutRuntime {
  final _cache = SqliteWorkoutCache();
  final _api = WorkoutApi(
    baseUrl: WorkoutApiConfig.baseUrl,
    client: http.Client(),
  );

  late final repository = RemoteWorkoutRepository(
    _api,
    _cache,
    legacy: LegacyWorkoutImport(LocalWorkoutRepository(), _api),
  );

  void dispose() {
    _api.close();
    unawaited(repository.drain().whenComplete(_cache.close));
  }
}
