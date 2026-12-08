import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/domain/models/mqtt_sensor.dart';
import 'package:lab_02/logic/mqtt/mqtt_cubit.dart';
import 'package:lab_02/services/mqtt_temperature_service.dart';

void main() {
  test(
    'MQTT status and temperature reach Cubit and subscriptions close',
    () async {
      final service = _FakeMqtt();
      final cubit = MqttCubit(service);
      final statuses = expectLater(
        cubit.stream.map((state) => state.status),
        emitsInOrder([
          TemperatureConnectionStatus.connecting,
          TemperatureConnectionStatus.connected,
          TemperatureConnectionStatus.connected,
        ]),
      );
      final connect = cubit.connect();
      await cubit.connect();
      expect(service.connects, 1);
      service.connection.complete();
      await connect;
      service.data.add(21.5);
      await statuses;
      expect(cubit.state.temperature, 21.5);
      await cubit.close();
      expect(service.cancellations, 2);
      service.data.add(50);
      expect(cubit.state.temperature, 21.5);
      await service.dispose();
    },
  );

  test('MQTT failure surfaces an error and allows a second attempt', () async {
    final service = _FakeMqtt();
    final cubit = MqttCubit(service);
    addTearDown(() async {
      await cubit.close();
      await service.dispose();
    });
    final first = cubit.connect();
    service.connection.completeError(StateError('broker unavailable'));
    await first;
    expect(cubit.state.status, TemperatureConnectionStatus.error);
    expect(cubit.state.error, 'Не вдалося підключитися до MQTT-брокера.');

    service.connection = Completer<void>();
    final retry = cubit.connect();
    service.connection.complete();
    await retry;
    await Future<void>.delayed(Duration.zero);
    expect(service.connects, 2);
    expect(cubit.state.error, isNull);
    expect(cubit.state.status, TemperatureConnectionStatus.connected);
  });
}

class _FakeMqtt extends MqttTemperatureService {
  _FakeMqtt()
    : super(const MqttSensor(host: 'localhost', port: 1883, topic: 't'));

  late final data = StreamController<double>.broadcast(
    onCancel: () => cancellations++,
  );
  late final events = StreamController<TemperatureConnectionStatus>.broadcast(
    onCancel: () => cancellations++,
  );
  var connection = Completer<void>();
  int connects = 0;
  int cancellations = 0;

  @override
  Stream<double> get temperatures => data.stream;

  @override
  Stream<TemperatureConnectionStatus> get statuses => events.stream;

  @override
  Future<void> connect() async {
    connects++;
    events.add(TemperatureConnectionStatus.connecting);
    await connection.future;
    events.add(TemperatureConnectionStatus.connected);
  }

  @override
  Future<void> dispose() async {
    await Future.wait([data.close(), events.close()]);
    await super.dispose();
  }
}
