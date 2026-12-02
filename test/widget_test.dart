import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/screens/dashboard_screen.dart';
import 'package:lab_02/screens/login_screen.dart';
import 'package:lab_02/screens/profile_screen.dart';
import 'package:lab_02/screens/registration_screen.dart';
import 'package:lab_02/screens/workout_screen.dart';

import 'support/navigation_fixture.dart';

void main() {
  // Перевірка початкового екрана без сесії.
  testWidgets('Login screen opens correctly', (tester) async {
    await openLogin(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  // Перехід із входу на реєстрацію.
  testWidgets('Login opens registration', (tester) async {
    await openLogin(tester);

    await tester.tap(find.text('Немає акаунта? Зареєструватися'));

    await tester.pumpAndSettle();

    expect(find.byType(RegistrationScreen), findsOneWidget);
  });

  // Успішний вхід.
  testWidgets('Valid login opens dashboard', (tester) async {
    await openDashboard(tester);

    expect(find.text('SmartFit Weather'), findsOneWidget);
  });

  // Неправильний пароль не дозволяє увійти.
  testWidgets('Wrong password blocks login', (tester) async {
    await openLogin(tester);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'demo@example.com',
    );

    await tester.enterText(
      find.byType(TextFormField).at(1),
      'WrongPassword123',
    );

    await tester.tap(find.text('Увійти'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);

    expect(find.byType(DashboardScreen), findsNothing);
  });

  // Перехід до тренувань.
  testWidgets('Dashboard opens workouts', (tester) async {
    await openDashboard(tester);

    final button = find.text('Переглянути тренування');

    await tester.ensureVisible(button);
    await tester.pumpAndSettle();

    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.byType(WorkoutScreen), findsOneWidget);
  });

  // Перехід до профілю.
  testWidgets('Dashboard opens profile', (tester) async {
    await openDashboard(tester);

    await tester.tap(find.byTooltip('Мій профіль'));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileScreen), findsOneWidget);
  });
}
