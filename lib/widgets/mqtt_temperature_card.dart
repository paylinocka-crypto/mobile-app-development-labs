import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_02/domain/models/mqtt_sensor.dart';
import 'package:lab_02/logic/mqtt/mqtt_cubit.dart';
import 'package:lab_02/widgets/mqtt_temperature_details.dart';

class MqttTemperatureCard extends StatelessWidget {
  const MqttTemperatureCard({super.key});

  String _statusText(TemperatureConnectionStatus status) => switch (status) {
    TemperatureConnectionStatus.disconnected => 'Не підключено',
    TemperatureConnectionStatus.connecting => 'Підключення...',
    TemperatureConnectionStatus.connected => 'Підключено до брокера',
    TemperatureConnectionStatus.error => 'Помилка підключення',
  };

  @override
  Widget build(BuildContext context) => BlocBuilder<MqttCubit, MqttState>(
    builder: (context, state) {
      final colors = Theme.of(context).colorScheme;
      final cubit = context.read<MqttCubit>();
      final isConnected = state.status == TemperatureConnectionStatus.connected;
      final isConnecting =
          state.status == TemperatureConnectionStatus.connecting;
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MQTT-датчик температури',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.sensors,
                    color: isConnected
                        ? colors.primary
                        : colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_statusText(state.status))),
                  if (isConnecting)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              MqttTemperatureDetails(
                temperature: state.temperature,
                sensor: cubit.sensor,
              ),
              if (state.error case final error?) ...[
                const SizedBox(height: 12),
                Text(error, style: TextStyle(color: colors.error)),
              ],
              const SizedBox(height: 16),
              if (!isConnected)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: isConnecting ? null : cubit.connect,
                    icon: const Icon(Icons.wifi),
                    label: Text(
                      state.status == TemperatureConnectionStatus.error
                          ? 'Повторити підключення'
                          : 'Підключитися до MQTT',
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
