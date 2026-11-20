import 'package:get/get.dart';

class AboutController extends GetxController {
  String get section => Get.parameters['section'] ?? '';
}
