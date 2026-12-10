import 'package:http/http.dart' as http;
import 'package:lab_02/data/legacy_workout_import.dart';
import 'package:lab_02/data/local_workout_repository.dart';
import 'package:lab_02/data/remote_workout_repository.dart';
import 'package:lab_02/data/sqlite_workout_cache.dart';
import 'package:lab_02/data/workout_api.dart';
import 'package:lab_02/data/workout_api_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WorkoutRuntime {
  WorkoutRuntime(this._local, this._preferences);

  final LocalWorkoutRepository _local;
  final SharedPreferencesAsync _preferences;
  final _cache = SqliteWorkoutCache();
  final _api = WorkoutApi(
    baseUrl: WorkoutApiConfig.baseUrl,
    client: http.Client(),
  );

  late final repository = RemoteWorkoutRepository(
    _api,
    _cache,
    legacy: LegacyWorkoutImport(_local, _api, prefs: _preferences),
  );

  Future<void> close() async {
    _api.close();
    await repository.drain().whenComplete(_cache.close);
  }
}
