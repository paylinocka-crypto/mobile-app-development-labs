import 'package:flutter/material.dart';
import 'package:lab_02/domain/models/mqtt_sensor.dart';

class MqttTemperatureDetails extends StatelessWidget {
  const MqttTemperatureDetails({
    required this.temperature,
    required this.sensor,
    super.key,
  });

  final double? temperature;
  final MqttSensor sensor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            temperature == null
                ? '-- °C'
                : '${temperature!.toStringAsFixed(1)} °C',
            style: Theme.of(context).textTheme.headlineLarge
                ?.copyWith(fontWeight: FontWeight.bold, color: colors.primary),
          ),
        ),

        const SizedBox(height: 12),

        Text(
          temperature == null
              ? 'Очікування даних від датчика'
              : 'Останнє отримане значення',
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 16),

        Text(
          'Брокер: ${sensor.host}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Text(
          'Топік: ${sensor.topic}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
