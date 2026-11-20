import 'package:get/get.dart';
import '../controllers/lease_controller.dart';

class LeaseBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => LeaseController(Get.find()));
}
