import 'package:flutter/material.dart';
import 'package:lab_02/widgets/mqtt_temperature_card.dart';
import 'package:lab_02/widgets/weather_card.dart';
import 'package:lab_02/widgets/workout_card.dart';

class DashboardOverview extends StatelessWidget {
  const DashboardOverview({required this.isTablet, super.key});

  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    const weather = WeatherCard(
      city: 'Львів',
      temperature: '+21 °C',
      condition: 'Сонячно',
      rainChance: '0%',
      windSpeed: '3 м/с',
    );

    const recommendation = WorkoutCard(
      title: 'Тренування на вулиці',
      reason: 'Погода суха та комфортна для активності.',
      icon: Icons.directions_run,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Добрий день!', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text(
          'Ось рекомендація для '
          'сьогоднішнього тренування.',
        ),
        const SizedBox(height: 24),

        if (isTablet)
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: weather),
              SizedBox(width: 16),
              Expanded(child: recommendation),
            ],
          )
        else ...[
          weather,
          const SizedBox(height: 16),
          recommendation,
        ],

        const SizedBox(height: 24),

        // ЛР4: MQTT-датчик.
        const MqttTemperatureCard(),

        const SizedBox(height: 24),

        // Демонстраційні показники.
        const Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Metric(icon: Icons.favorite, value: '74', label: 'Пульс'),
                _Metric(
                  icon: Icons.directions_walk,
                  value: '6250',
                  label: 'Кроки',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 32),
        const SizedBox(height: 8),
        Text(value, style: Theme.of(context).textTheme.titleLarge),
        Text(label),
      ],
    );
  }
}
