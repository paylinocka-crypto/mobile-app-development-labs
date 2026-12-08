import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/data/local_auth_repository.dart';
import 'package:lab_02/data/network_aware_auth_repository.dart';
import 'package:lab_02/main.dart';

import 'support/session_guard_fixture.dart';

void main() {
  testWidgets('a stored profile and logout work without a network', (
    tester,
  ) async {
    const id = 'saved-profile==';
    const name = 'Демо профіль';
    const email = 'offline@example.test';
    FlutterSecureStorage.setMockInitialValues({
      'smartfit_current_user_v1': id,
      'smartfit_accounts_v1': jsonEncode([
        {'id': id, 'name': name, 'email': email},
      ]),
    });
    final local = LocalAuthRepository();
    final offline = NetworkAwareAuthRepository(
      delegate: local,
      checkNetwork: () async => false,
    );
    await tester.pumpWidget(
      SmartFitApp(
        authRepository: offline,
        workoutRepository: FakeWorkoutRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Мій профіль'));
    await tester.pumpAndSettle();
    expect(find.text(name), findsWidgets);
    expect(find.text(email), findsWidgets);
    expect((await local.getCurrentUser())?.id, id);

    await tester.tap(find.text('Вийти з акаунта'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Вийти'));
    await tester.pumpAndSettle();
    expect(find.text('Увійти'), findsOneWidget);
    expect(await local.getCurrentUser(), isNull);
  });
}
