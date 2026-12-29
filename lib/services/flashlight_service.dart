import 'package:my_flashlight_plugin/my_flashlight_plugin.dart';

class FlashlightService {
  const FlashlightService();

  Future<FlashlightResult> toggle() => MyFlashlightPlugin.toggle();
}
