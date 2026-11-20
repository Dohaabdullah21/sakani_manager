import 'package:get/get.dart';
import '../controllers/settings_controller.dart';
import '../../../pin/presentation/controllers/pin_controller.dart';

class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SettingsController(Get.find()));
    Get.lazyPut(() => PinController(Get.find()));
  }
}
