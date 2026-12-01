import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:lab_02/data/local_auth_repository.dart';
import 'package:lab_02/data/local_workout_repository.dart';
import 'package:lab_02/data/network_aware_auth_repository.dart';
import 'package:lab_02/data/workout_runtime.dart';

import 'package:lab_02/domain/repositories/auth_repository.dart';
import 'package:lab_02/domain/repositories/workout_repository.dart';

import 'package:lab_02/screens/dashboard_screen.dart';
import 'package:lab_02/screens/login_screen.dart';
import 'package:lab_02/screens/profile_screen.dart';
import 'package:lab_02/screens/registration_screen.dart';
import 'package:lab_02/screens/workout_screen.dart';
import 'package:lab_02/widgets/session_guard.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartFitApp());
}

class SmartFitApp extends StatefulWidget {
  const SmartFitApp({this.authRepository, this.workoutRepository, super.key});

  final AuthRepository? authRepository;
  final WorkoutRepository? workoutRepository;

  @override
  State<SmartFitApp> createState() => _SmartFitAppState();
}

class _SmartFitAppState extends State<SmartFitApp> {
  late final AuthRepository _localAuth = NetworkAwareAuthRepository(
    delegate: LocalAuthRepository(),
  );
  late final WorkoutRepository _localWorkouts = LocalWorkoutRepository();
  WorkoutRuntime? _runtime;

  WorkoutRepository _defaultWorkouts() {
    if (kIsWeb ||
        !const {
          TargetPlatform.android,
          TargetPlatform.iOS,
          TargetPlatform.macOS,
        }.contains(defaultTargetPlatform)) {
      return _localWorkouts;
    }
    return (_runtime ??= WorkoutRuntime()).repository;
  }

  @override
  void dispose() {
    _runtime?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = widget.authRepository ?? _localAuth;
    final workouts = widget.workoutRepository ?? _defaultWorkouts();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SmartFit Weather',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),

      // ЛР4: спочатку перевіряємо збережену сесію.
      initialRoute: '/dashboard',

      routes: {
        '/login': (context) => LoginScreen(authRepository: auth),
        '/register': (context) => RegistrationScreen(authRepository: auth),
        '/dashboard': (context) => SessionGuard(
          authRepository: auth,
          builder: (context) => DashboardScreen(
            authRepository: auth,
            workoutRepository: workouts,
          ),
        ),
        '/workouts': (context) => SessionGuard(
          authRepository: auth,
          builder: (context) => const WorkoutScreen(),
        ),
        '/profile': (context) => SessionGuard(
          authRepository: auth,
          builder: (context) => ProfileScreen(authRepository: auth),
        ),
      },
    );
  }
}
