import 'package:flutter/material.dart';
import 'package:lab_02/screens/dashboard_screen.dart';
import 'package:lab_02/screens/login_screen.dart';
import 'package:lab_02/screens/profile_screen.dart';
import 'package:lab_02/screens/registration_screen.dart';
import 'package:lab_02/screens/workout_screen.dart';
import 'package:lab_02/widgets/session_guard.dart';

class AppRoutes extends StatelessWidget {
  const AppRoutes({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'SmartFit Weather',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      useMaterial3: true,
    ),
    initialRoute: '/dashboard',
    routes: {
      '/login': (_) => const LoginScreen(),
      '/register': (_) => const RegistrationScreen(),
      '/dashboard': (_) =>
          SessionGuard(builder: (_) => const DashboardScreen()),
      '/workouts': (_) => SessionGuard(builder: (_) => const WorkoutScreen()),
      '/profile': (_) => SessionGuard(builder: (_) => const ProfileScreen()),
    },
  );
}
