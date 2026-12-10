import 'package:flutter/material.dart';
import 'package:lab_02/widgets/dashboard_overview.dart';
import 'package:lab_02/widgets/network_warning_banner.dart';
import 'package:lab_02/widgets/workout_manager.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('SmartFit Weather'),
      actions: [
        IconButton(
          onPressed: () => Navigator.pushNamed(context, '/profile'),
          icon: const Icon(Icons.person),
          tooltip: 'Мій профіль',
        ),
      ],
    ),
    body: SafeArea(
      child: Column(
        children: [
          const NetworkWarningBanner(),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isTablet = constraints.maxWidth >= 700;
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DashboardOverview(isTablet: isTablet),
                          const SizedBox(height: 24),
                          const WorkoutManager(),
                          const SizedBox(height: 20),
                          FilledButton.icon(
                            onPressed: () =>
                                Navigator.pushNamed(context, '/workouts'),
                            icon: const Icon(Icons.fitness_center),
                            label: const Text('Переглянути тренування'),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
