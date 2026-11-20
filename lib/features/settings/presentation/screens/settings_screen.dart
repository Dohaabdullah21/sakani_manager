// GetX 4 uses the Flutter SDK's Material types for its navigator and themes.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/settings_controller.dart';
import '../../../pin/presentation/controllers/pin_controller.dart';

class SettingsScreen extends GetView<SettingsController> {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final pin = Get.find<PinController>();
    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr)),
      body: SafeArea(
        child: ListView(
          children: [
            ListTile(
              leading: const Icon(Icons.language),
              title: Text('language'.tr),
              trailing: Text((Get.locale?.languageCode ?? 'ar').tr),
              onTap: () => Get.bottomSheet(
                Material(
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final l in ['ar', 'en'])
                          ListTile(
                            title: Text(l.tr),
                            onTap: () => controller.language(l),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Obx(
              () => SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined),
                title: Text('dark'.tr),
                value: controller.dark.value,
                onChanged: controller.toggle,
              ),
            ),
            Obx(
              () => ListTile(
                leading: const Icon(Icons.lock_outline),
                title: Text(
                  (pin.session.enabled.value ? 'changePin' : 'enablePin').tr,
                ),
                onTap: () => pin.configure(),
              ),
            ),
            Obx(
              () => pin.session.enabled.value
                  ? ListTile(
                      title: Text('disablePin'.tr),
                      onTap: () => pin.configure(disable: true),
                    )
                  : const SizedBox.shrink(),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text('about'.tr),
              onTap: () => Get.toNamed('/about/application'),
            ),
            Obx(
              () => ListTile(
                leading: const Icon(Icons.playlist_add),
                title: Text('demo'.tr),
                onTap: controller.busy.value ? null : controller.demo,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
