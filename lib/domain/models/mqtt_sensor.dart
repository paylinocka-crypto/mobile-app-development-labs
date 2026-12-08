enum TemperatureConnectionStatus { disconnected, connecting, connected, error }

class MqttSensor {
  const MqttSensor({
    required this.host,
    required this.port,
    required this.topic,
  });

  final String host;
  final int port;
  final String topic;
}
