// GetX 4 uses the Flutter SDK's Material types for its navigator and themes.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../../../core/widgets/feedback.dart';

class SettingsController extends GetxController {
  final SettingsRepository repo;
  SettingsController(this.repo);
  late final dark = repo.read().dark.obs;
  late final Worker worker;
  @override
  void onInit() {
    super.onInit();
    worker = ever<bool>(
      dark,
      (v) => Get.changeThemeMode(v ? ThemeMode.dark : ThemeMode.light),
    );
  }

  Future<void> toggle(bool value) async {
    try {
      await repo.dark(value);
      dark.value = value;
    } catch (e) {
      message(errorKey(e), error: true);
    }
  }

  Future<void> language(String value) async {
    try {
      await repo.language(value);
      Get.back();
      await Get.updateLocale(Locale(value));
    } catch (e) {
      message(errorKey(e), error: true);
    }
  }

  final busy = false.obs;
  Future<void> demo() async {
    if (busy.value) return;
    busy.value = true;
    try {
      if (await confirm('demoConfirm')) {
        await repo.addDemo();
        message('saved');
      }
    } catch (e) {
      message(errorKey(e), error: true);
    } finally {
      busy.value = false;
    }
  }

  @override
  void onClose() {
    worker.dispose();
    super.onClose();
  }
}
