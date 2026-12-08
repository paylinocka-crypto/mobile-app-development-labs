import 'package:mqtt_client/mqtt_client.dart';

// Перетворення текстового повідомлення на температуру.
// Некоректні значення ігноруємо.
double? parseTemperaturePayload(String payload) {
  final text = payload.trim().replaceAll(',', '.');
  final value = double.tryParse(text);

  if (value == null || !value.isFinite) {
    return null;
  }

  // Допустимий діапазон для демонстраційного датчика.
  if (value < -60 || value > 80) {
    return null;
  }

  return value;
}

Iterable<double> mqttTemperatures(
  List<MqttReceivedMessage<MqttMessage>> messages,
  String topic,
) sync* {
  for (final received in messages) {
    final message = received.payload;
    if (received.topic != topic || message is! MqttPublishMessage) continue;
    final payload = MqttPublishPayload.bytesToStringAsString(
      message.payload.message,
    );
    final temperature = parseTemperaturePayload(payload);
    if (temperature != null) yield temperature;
  }
}
