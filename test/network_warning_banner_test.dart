import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/logic/network/network_cubit.dart';
import 'package:lab_02/services/network_status_service.dart';
import 'package:lab_02/widgets/network_warning_banner.dart';

class FakeNetworkStatusService extends NetworkStatusService {
  FakeNetworkStatusService(this.current);

  @override
  bool? current;

  late final changesController = StreamController<bool?>.broadcast(
    onListen: () => subscriptions++,
    onCancel: () => cancellations++,
  );
  int starts = 0;
  int subscriptions = 0;
  int cancellations = 0;

  @override
  Stream<bool?> get changes => changesController.stream;

  @override
  Future<void> start() async => starts++;

  @override
  Future<bool?> refresh() async => current;

  void change(bool? connected) {
    current = connected;
    changesController.add(connected);
  }

  @override
  Future<void> dispose() async {
    await changesController.close();
    await super.dispose();
  }
}

Widget _app(FakeNetworkStatusService service) => BlocProvider(
  create: (_) => NetworkCubit(service),
  child: const MaterialApp(home: Scaffold(body: NetworkWarningBanner())),
);

void main() {
  testWidgets('Lab04: offline warning is displayed', (tester) async {
    final service = FakeNetworkStatusService(false);
    await tester.pumpWidget(_app(service));
    expect(find.textContaining('Немає мережевого підключення'), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await service.dispose();
  });

  testWidgets('Lab04: warning reacts to network changes', (tester) async {
    final service = FakeNetworkStatusService(true);
    await tester.pumpWidget(_app(service));
    expect(find.textContaining('Немає мережевого підключення'), findsNothing);

    service.change(false);
    await tester.pumpAndSettle();
    expect(find.textContaining('Немає мережевого підключення'), findsOneWidget);

    service.change(true);
    await tester.pumpAndSettle();
    expect(find.textContaining('Немає мережевого підключення'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(
      (service.starts, service.subscriptions, service.cancellations),
      (1, 1, 1),
    );
    await service.dispose();
  });
}
