import 'dart:async';

import 'package:lab_02/domain/models/mqtt_sensor.dart';
import 'package:lab_02/services/temperature_payload.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttTemperatureService {
  MqttTemperatureService(this.sensor);

  final MqttSensor sensor;
  final _temperatures = StreamController<double>.broadcast();
  final _statuses = StreamController<TemperatureConnectionStatus>.broadcast();

  MqttServerClient? _client;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? _messages;
  var _status = TemperatureConnectionStatus.disconnected;
  bool _disposed = false;

  TemperatureConnectionStatus get status => _status;
  Stream<TemperatureConnectionStatus> get statuses => _statuses.stream;
  Stream<double> get temperatures => _temperatures.stream;

  static double? parseTemperature(String payload) =>
      parseTemperaturePayload(payload);

  Future<void> connect() async {
    if (_disposed) throw StateError('MQTT-сервіс уже закрито');
    if (_status == TemperatureConnectionStatus.connecting ||
        _status == TemperatureConnectionStatus.connected) {
      return;
    }
    _publish(TemperatureConnectionStatus.connecting);
    final clientId = 'smartfit_${DateTime.now().microsecondsSinceEpoch}';
    final client = MqttServerClient(sensor.host, clientId)
      ..port = sensor.port
      ..keepAlivePeriod = 20
      ..logging(on: false)
      ..setProtocolV311()
      ..connectionMessage = MqttConnectMessage()
          .withClientIdentifier(clientId)
          .startClean();
    _client = client;
    client.onDisconnected = () {
      if (_client == client &&
          _status == TemperatureConnectionStatus.connected) {
        unawaited(_messages?.cancel());
        _messages = null;
        _client = null;
        _publish(TemperatureConnectionStatus.disconnected);
      }
    };

    try {
      await client.connect().timeout(const Duration(seconds: 12));
      if (_disposed) {
        client.disconnect();
        return;
      }
      final updates = client.updates;
      if (client.connectionStatus?.state != MqttConnectionState.connected ||
          updates == null ||
          client.subscribe(sensor.topic, MqttQos.atMostOnce) == null) {
        throw StateError('Не вдалося підключитися до MQTT');
      }
      _messages = updates.listen((messages) {
        if (_disposed || _client != client) return;
        for (final temperature in mqttTemperatures(messages, sensor.topic)) {
          _temperatures.add(temperature);
        }
      });
      _publish(TemperatureConnectionStatus.connected);
    } catch (_) {
      await _messages?.cancel();
      _messages = null;
      _client = null;
      client.disconnect();
      _publish(TemperatureConnectionStatus.error);
      rethrow;
    }
  }

  void _publish(TemperatureConnectionStatus status) {
    if (_disposed || _status == status) return;
    _status = status;
    _statuses.add(status);
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _messages?.cancel();
    _messages = null;
    _client?.disconnect();
    _client = null;
    await Future.wait([_temperatures.close(), _statuses.close()]);
  }
}
