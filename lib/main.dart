import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_02/app/app_dependencies.dart';
import 'package:lab_02/app/app_routes.dart';
import 'package:lab_02/domain/repositories/auth_repository.dart';
import 'package:lab_02/domain/repositories/workout_repository.dart';
import 'package:lab_02/logic/auth/auth_cubit.dart';
import 'package:lab_02/logic/auth/auth_state.dart';
import 'package:lab_02/logic/flashlight/flashlight_cubit.dart';
import 'package:lab_02/logic/mqtt/mqtt_cubit.dart';
import 'package:lab_02/logic/network/network_cubit.dart';
import 'package:lab_02/logic/workouts/workout_cubit.dart';
import 'package:lab_02/services/flashlight_service.dart';
import 'package:lab_02/services/mqtt_temperature_service.dart';
import 'package:lab_02/services/network_status_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartFitApp());
}

class SmartFitApp extends StatelessWidget {
  const SmartFitApp({
    this.authRepository,
    this.workoutRepository,
    this.networkService,
    this.mqttService,
    this.flashlightService,
    super.key,
  });

  final AuthRepository? authRepository;
  final WorkoutRepository? workoutRepository;
  final NetworkStatusService? networkService;
  final MqttTemperatureService? mqttService;
  final FlashlightService? flashlightService;

  @override
  Widget build(BuildContext context) => RepositoryProvider<AppDependencies>(
    key: ValueKey((
      authRepository,
      workoutRepository,
      networkService,
      mqttService,
      flashlightService,
    )),
    create: (_) => AppDependencies(
      authRepository: authRepository,
      workoutRepository: workoutRepository,
      networkService: networkService,
      mqttService: mqttService,
      flashlightService: flashlightService,
    ),
    dispose: (dependencies) => unawaited(dependencies.close()),
    child: MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              AuthCubit(context.read<AppDependencies>().auth)..restore(),
        ),
        BlocProvider(
          create: (context) =>
              WorkoutCubit(context.read<AppDependencies>().workouts),
        ),
        BlocProvider(
          create: (context) =>
              NetworkCubit(context.read<AppDependencies>().network),
        ),
        BlocProvider(
          create: (context) => MqttCubit(context.read<AppDependencies>().mqtt),
        ),
        BlocProvider(
          create: (context) =>
              FlashlightCubit(context.read<AppDependencies>().flashlight),
        ),
      ],
      child: BlocListener<AuthCubit, AuthState>(
        listenWhen: (before, after) => before.user?.id != after.user?.id,
        listener: (context, state) {
          unawaited(context.read<WorkoutCubit>().selectUser(state.user?.id));
        },
        child: const AppRoutes(),
      ),
    ),
  );
}
