import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_02/services/flashlight_service.dart';
import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';

typedef FlashlightState = ({bool busy, String? message});

const unavailableFlashlightMessage =
    'Ліхтарик недоступний. '
    'Ваш пристрій або платформа не підтримує цю функцію';

class FlashlightCubit extends Cubit<FlashlightState> {
  FlashlightCubit(this._service) : super((busy: false, message: null));

  final FlashlightService _service;

  Future<void> toggle() async {
    if (isClosed || state.busy) return;
    emit((busy: true, message: null));
    final FlashlightResult result;
    try {
      result = await _service.toggle();
    } catch (_) {
      if (!isClosed) {
        emit((busy: false, message: _text(FlashlightResult.failed)));
      }
      return;
    }
    if (!isClosed) emit((busy: false, message: _text(result)));
  }

  String _text(FlashlightResult result) => switch (result) {
    FlashlightResult.enabled => 'Ліхтарик увімкнено.',
    FlashlightResult.disabled => 'Ліхтарик вимкнено.',
    FlashlightResult.unsupported ||
    FlashlightResult.noFlash => unavailableFlashlightMessage,
    FlashlightResult.permissionDenied => 'Доступ до ліхтарика заборонено.',
    FlashlightResult.cameraBusy => 'Камера зайнята. Спробуйте пізніше.',
    FlashlightResult.busy => 'Ліхтарик ще перемикається.',
    FlashlightResult.inactive =>
      'Поверніться до застосунку, '
          'щоб скористатися ліхтариком.',
    FlashlightResult.timeout => 'Пристрій не підтвердив зміну стану ліхтарика.',
    FlashlightResult.unavailable => 'Сервіс ліхтарика тимчасово недоступний.',
    FlashlightResult.failed => 'Не вдалося перемкнути ліхтарик.',
  };
}
