import 'package:flutter/foundation.dart';
import 'package:lab_02/data/local_auth_repository.dart';
import 'package:lab_02/data/local_workout_repository.dart';
import 'package:lab_02/data/network_aware_auth_repository.dart';
import 'package:lab_02/data/workout_runtime.dart';
import 'package:lab_02/domain/models/mqtt_sensor.dart';
import 'package:lab_02/domain/repositories/auth_repository.dart';
import 'package:lab_02/domain/repositories/workout_repository.dart';
import 'package:lab_02/services/flashlight_service.dart';
import 'package:lab_02/services/mqtt_temperature_service.dart';
import 'package:lab_02/services/network_status_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppDependencies {
  AppDependencies({
    AuthRepository? authRepository,
    WorkoutRepository? workoutRepository,
    NetworkStatusService? networkService,
    MqttTemperatureService? mqttService,
    FlashlightService? flashlightService,
  }) : network = networkService ?? NetworkStatusService(),
       mqtt = mqttService ?? MqttTemperatureService(_sensor),
       flashlight = flashlightService ?? const FlashlightService(),
       _ownsNetwork = networkService == null,
       _ownsMqtt = mqttService == null {
    auth =
        authRepository ??
        NetworkAwareAuthRepository(
          delegate: LocalAuthRepository(),
          checkNetwork: network.refresh,
        );
    if (workoutRepository != null) {
      workouts = workoutRepository;
    } else {
      final preferences = SharedPreferencesAsync();
      final local = LocalWorkoutRepository(preferences: preferences);
      _runtime = _usesSqlite ? WorkoutRuntime(local, preferences) : null;
      workouts = _runtime?.repository ?? local;
    }
  }

  static const _sensor = MqttSensor(
    host: 'broker.hivemq.com',
    port: 1883,
    topic: 'smartfit/lab04/demo-4f7b93/temperature',
  );

  static bool get _usesSqlite =>
      !kIsWeb &&
      const {
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }.contains(defaultTargetPlatform);

  final NetworkStatusService network;
  final MqttTemperatureService mqtt;
  final FlashlightService flashlight;
  final bool _ownsNetwork;
  final bool _ownsMqtt;
  late final AuthRepository auth;
  late final WorkoutRepository workouts;
  WorkoutRuntime? _runtime;

  Future<void> close() => Future.wait<void>([
    if (_runtime case final runtime?) runtime.close(),
    if (_ownsNetwork) network.dispose(),
    if (_ownsMqtt) mqtt.dispose(),
  ]);
}
