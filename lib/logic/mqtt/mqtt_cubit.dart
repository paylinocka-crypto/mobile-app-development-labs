import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_02/domain/models/mqtt_sensor.dart';
import 'package:lab_02/services/mqtt_temperature_service.dart';

typedef MqttState = ({
  TemperatureConnectionStatus status,
  double? temperature,
  String? error,
});

class MqttCubit extends Cubit<MqttState> {
  MqttCubit(this._service)
    : super((status: _service.status, temperature: null, error: null)) {
    _statuses = _service.statuses.listen((status) {
      if (isClosed) return;
      emit((
        status: status,
        temperature: state.temperature,
        error: status == TemperatureConnectionStatus.error
            ? _connectionError
            : null,
      ));
    });
    _temperatures = _service.temperatures.listen((temperature) {
      if (!isClosed) {
        emit((status: state.status, temperature: temperature, error: null));
      }
    });
  }

  static const _connectionError = 'Не вдалося підключитися до MQTT-брокера.';
  final MqttTemperatureService _service;
  late final StreamSubscription<double> _temperatures;
  late final StreamSubscription<TemperatureConnectionStatus> _statuses;
  bool _connecting = false;

  MqttSensor get sensor => _service.sensor;

  Future<void> connect() async {
    if (isClosed || _connecting) return;
    _connecting = true;
    try {
      await _service.connect();
    } catch (_) {
      if (!isClosed) {
        emit((
          status: TemperatureConnectionStatus.error,
          temperature: state.temperature,
          error: _connectionError,
        ));
      }
    } finally {
      _connecting = false;
    }
  }

  @override
  Future<void> close() async {
    final closing = super.close();
    await Future.wait([_temperatures.cancel(), _statuses.cancel()]);
    await closing;
  }
}
