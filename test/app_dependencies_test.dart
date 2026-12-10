import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/app/app_dependencies.dart';
import 'package:lab_02/domain/models/app_user.dart';
import 'package:lab_02/logic/auth/auth_cubit.dart';
import 'package:lab_02/logic/mqtt/mqtt_cubit.dart';
import 'package:lab_02/logic/network/network_cubit.dart';
import 'package:lab_02/logic/workouts/workout_cubit.dart';
import 'package:lab_02/main.dart';
import 'package:lab_02/screens/dashboard_screen.dart';
import 'package:lab_02/screens/profile_screen.dart';
import 'package:lab_02/services/network_status_service.dart';

import 'support/session_guard_fixture.dart';

void main() {
  test('the default auth gate reuses the injected network service', () async {
    final network = _CountingNetwork();
    final dependencies = AppDependencies(
      workoutRepository: FakeWorkoutRepository(),
      networkService: network,
    );
    final auth = AuthCubit(dependencies.auth);
    final monitor = NetworkCubit(dependencies.network);
    await auth.signIn(email: 'demo@example.test', password: 'Password123');

    expect(auth.state.error, offlineSignInMessage);
    expect((network.starts, network.refreshes), (1, 1));

    await auth.close();
    await monitor.close();
    await dependencies.close();
    expect(network.closes, 0);
    await network.dispose();
  });

  testWidgets('routes and rebuilds share one dependency graph', (tester) async {
    final network = _CountingNetwork();
    final auth = FakeAuthRepository(
      currentUser: const AppUser(
        id: 'person',
        name: 'Тестовий профіль',
        email: 'demo@example.test',
      ),
    );
    final workouts = FakeWorkoutRepository();

    SmartFitApp app() => SmartFitApp(
      authRepository: auth,
      workoutRepository: workouts,
      networkService: network,
    );

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    final home = tester.element(find.byType(DashboardScreen));
    final dependencies = home.read<AppDependencies>();
    final cubits = (
      home.read<AuthCubit>(),
      home.read<WorkoutCubit>(),
      home.read<NetworkCubit>(),
      home.read<MqttCubit>(),
    );
    expect(dependencies.auth, same(auth));
    expect(dependencies.workouts, same(workouts));

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Мій профіль'));
    await tester.pumpAndSettle();
    final profile = tester.element(find.byType(ProfileScreen));
    expect(profile.read<AppDependencies>(), same(dependencies));
    expect((
      profile.read<AuthCubit>(),
      profile.read<WorkoutCubit>(),
      profile.read<NetworkCubit>(),
      profile.read<MqttCubit>(),
    ), cubits);
    expect(network.starts, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(cubits.$1.isClosed && cubits.$2.isClosed, isTrue);
    expect(cubits.$3.isClosed && cubits.$4.isClosed, isTrue);
    expect(network.closes, 0);
    await network.dispose();
  });
}

class _CountingNetwork extends NetworkStatusService {
  int starts = 0;
  int refreshes = 0;
  int closes = 0;

  @override
  Future<void> start() async {
    starts++;
  }

  @override
  Future<bool?> refresh() async {
    refreshes++;
    return false;
  }

  @override
  Future<void> dispose() async {
    closes++;
    await super.dispose();
  }
}
