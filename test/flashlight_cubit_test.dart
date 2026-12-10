import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02/logic/flashlight/flashlight_cubit.dart';
import 'package:lab_02/services/flashlight_service.dart';
import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';

void main() {
  test(
    'a published busy snapshot is immutable and late replies are ignored',
    () async {
      final pending = Completer<FlashlightResult>();
      final cubit = FlashlightCubit(_FunctionFlashlight(() => pending.future));
      final initial = cubit.state;
      final operation = cubit.toggle();
      final busy = cubit.state;
      expect(initial, (busy: false, message: null));
      expect(busy, (busy: true, message: null));
      await cubit.close();
      pending.complete(FlashlightResult.enabled);
      await operation;
      expect(cubit.state, busy);
      expect(initial, (busy: false, message: null));
    },
  );

  test(
    'unexpected service error ends pending independently of camera busy',
    () async {
      var calls = 0;
      final cubit = FlashlightCubit(
        _FunctionFlashlight(() async {
          if (calls++ == 0) throw StateError('fixture');
          return FlashlightResult.cameraBusy;
        }),
      );
      addTearDown(cubit.close);
      await cubit.toggle();
      expect(cubit.state, (
        busy: false,
        message: 'Не вдалося перемкнути ліхтарик.',
      ));
      await cubit.toggle();
      expect(cubit.state.message, 'Камера зайнята. Спробуйте пізніше.');
    },
  );
}

class _FunctionFlashlight extends FlashlightService {
  const _FunctionFlashlight(this._operation);

  final Future<FlashlightResult> Function() _operation;

  @override
  Future<FlashlightResult> toggle() => _operation();
}
