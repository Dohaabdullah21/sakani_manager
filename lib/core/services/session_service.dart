import 'package:get/get.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';

class SessionService extends GetxService {
  final SettingsRepository settings;
  SessionService(this.settings);
  final enabled = false.obs;
  bool unlocked = false;
  bool get locked => enabled.value && !unlocked;
  Future<void> init() async {
    enabled.value = await settings.hasPin();
  }

  Future<bool> unlock(String pin) async {
    unlocked = await settings.verify(pin);
    return unlocked;
  }
}
