import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/domain/models/app_user.dart';
import 'package:lab_02/logic/flashlight/flashlight_cubit.dart';
import 'package:lab_02/main.dart';
import 'package:lab_02/services/flashlight_service.dart';
import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';

import 'support/session_guard_fixture.dart';

final _avatar = find.byType(CircleAvatar);

void main() {
  testWidgets('short tap is inert, repeated long presses toggle', (
    tester,
  ) async {
    final hardware = _FakeFlashlight([
      FlashlightResult.enabled,
      FlashlightResult.disabled,
    ]);
    await _openProfile(tester, hardware);

    await tester.tap(_avatar);
    await tester.pumpAndSettle();
    expect(hardware.calls, 0);

    await tester.longPress(_avatar);
    await tester.pumpAndSettle();
    expect(find.text('Ліхтарик увімкнено.'), findsOneWidget);
    await tester.longPress(_avatar);
    await tester.pumpAndSettle();
    expect(find.text('Ліхтарик вимкнено.'), findsOneWidget);
    expect(hardware.calls, 2);
  });

  for (final result in [
    FlashlightResult.unsupported,
    FlashlightResult.noFlash,
  ]) {
    testWidgets('${result.name} preserves the profile', (tester) async {
      await _openProfile(tester, _FakeFlashlight([result]));

      await tester.longPress(_avatar);
      await tester.pumpAndSettle();
      expect(find.text(unavailableFlashlightMessage), findsOneWidget);
      expect(find.text('Мій профіль'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a permission error is distinct from missing support', (
    tester,
  ) async {
    await _openProfile(
      tester,
      _FakeFlashlight([FlashlightResult.permissionDenied]),
    );
    await tester.longPress(_avatar);
    await tester.pumpAndSettle();
    expect(find.text('Доступ до ліхтарика заборонено.'), findsOneWidget);
    expect(find.text(unavailableFlashlightMessage), findsNothing);
  });

  testWidgets('pending operation suppresses rapid taps and resume adds none', (
    tester,
  ) async {
    final result = Completer<FlashlightResult>();
    final hardware = _FakeFlashlight([])..pending = result.future;
    await _openProfile(tester, hardware);
    await tester.longPress(_avatar);
    await tester.longPress(_avatar);
    expect(hardware.calls, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    result.complete(FlashlightResult.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(hardware.calls, 1);
    expect(find.byType(SnackBar), findsOneWidget);
  });
}

Future<void> _openProfile(
  WidgetTester tester,
  FlashlightService hardware,
) async {
  await tester.pumpWidget(
    SmartFitApp(
      authRepository: FakeAuthRepository(
        currentUser: const AppUser(
          id: 'fixture',
          name: 'QA',
          email: 'fixture@example.test',
        ),
      ),
      workoutRepository: FakeWorkoutRepository(),
      flashlightService: hardware,
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Мій профіль'));
  await tester.pumpAndSettle();
}

class _FakeFlashlight extends FlashlightService {
  _FakeFlashlight(this.outcomes);

  final List<FlashlightResult> outcomes;
  Future<FlashlightResult>? pending;
  int calls = 0;

  @override
  Future<FlashlightResult> toggle() async {
    final index = calls++;
    return pending ?? Future.value(outcomes[index]);
  }
}
