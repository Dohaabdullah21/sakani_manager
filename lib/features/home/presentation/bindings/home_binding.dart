import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../../data/repositories/dashboard_repository_impl.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HomeController(DashboardRepositoryImpl(Get.find())));
  }
}
