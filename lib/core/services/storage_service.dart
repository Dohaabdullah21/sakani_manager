import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class StorageService extends GetxService {
  final box = GetStorage('sakani');
  Future<StorageService> init() async {
    await GetStorage.init('sakani');
    return this;
  }
}
