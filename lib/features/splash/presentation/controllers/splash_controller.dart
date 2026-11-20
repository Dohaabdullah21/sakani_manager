import 'package:get/get.dart';
import '../../../../core/services/session_service.dart';

class SplashController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    Get.offAllNamed(Get.find<SessionService>().locked ? '/pin' : '/home');
  }
}
