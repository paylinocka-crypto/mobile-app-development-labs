import 'package:flutter/material.dart';
import 'package:lab_02/domain/models/app_user.dart';
import 'package:lab_02/domain/repositories/auth_repository.dart';
import 'package:lab_02/domain/repositories/workout_repository.dart';
import 'package:lab_02/widgets/dashboard_overview.dart';
import 'package:lab_02/widgets/network_warning_banner.dart';
import 'package:lab_02/widgets/workout_manager.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.authRepository,
    required this.workoutRepository,
    super.key,
  });

  final AuthRepository authRepository;
  final WorkoutRepository workoutRepository;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<AppUser?> _currentUserFuture;

  @override
  void initState() {
    super.initState();

    _currentUserFuture = widget.authRepository.getCurrentUser();
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.authRepository != widget.authRepository) {
      _currentUserFuture = widget.authRepository.getCurrentUser();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartFit Weather'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
            icon: const Icon(Icons.person),
            tooltip: 'Мій профіль',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ЛР4: попередження залишається вгорі
            // навіть під час прокручування сторінки.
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

                            // ЛР3: CRUD тренувань.
                            FutureBuilder<AppUser?>(
                              future: _currentUserFuture,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState !=
                                    ConnectionState.done) {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }

                                if (snapshot.hasError) {
                                  return const Text(
                                    'Не вдалося отримати '
                                    'дані користувача',
                                  );
                                }

                                final user = snapshot.data;

                                if (user == null) {
                                  return const Text(
                                    'Увійдіть, щоб '
                                    'керувати тренуваннями',
                                  );
                                }

                                return WorkoutManager(
                                  repository: widget.workoutRepository,
                                  userId: user.id,
                                );
                              },
                            ),

                            const SizedBox(height: 20),

                            FilledButton.icon(
                              onPressed: () {
                                Navigator.pushNamed(context, '/workouts');
                              },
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
}
