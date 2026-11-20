// GetX 4 uses the Flutter SDK's Material types for its navigator and themes.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/session_service.dart';
import '../../../../core/widgets/feedback.dart';
import '../../../../core/errors/rule_error.dart';

class PinController extends GetxController {
  final SessionService session;
  PinController(this.session);
  final busy = false.obs;
  bool valid(String pin) =>
      GetUtils.isNumericOnly(pin) && RegExp(r'^[0-9]{4,8}$').hasMatch(pin);
  Future<void> unlock(String value) async {
    if (busy.value) return;
    busy.value = true;
    try {
      if (!valid(value) || !await session.unlock(value))
        throw const RuleError('incorrectPin');
      Get.offAllNamed('/home');
    } catch (e) {
      message(errorKey(e), error: true);
    } finally {
      busy.value = false;
    }
  }

  void configure({bool disable = false}) {
    String old = '', pin = '', again = '';
    final enabled = session.enabled.value;
    Widget field(String label, ValueChanged<String> changed) => TextField(
      key: ValueKey(label),
      onChanged: changed,
      obscureText: true,
      maxLength: 8,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label.tr),
    );
    Get.defaultDialog(
      title:
          (disable
                  ? 'disablePin'
                  : enabled
                  ? 'changePin'
                  : 'enablePin')
              .tr,
      barrierDismissible: false,
      content: FlexiblePinForm(
        children: [
          if (enabled) field('oldPin', (v) => old = v),
          if (!disable) ...[
            field('newPin', (v) => pin = v),
            field('repeatPin', (v) => again = v),
          ],
          Obx(
            () => FilledButton(
              onPressed: busy.value
                  ? null
                  : () async {
                      busy.value = true;
                      try {
                        if (enabled && !await session.settings.verify(old))
                          throw const RuleError('incorrectPin');
                        if (!disable && (!valid(pin) || pin != again))
                          throw const RuleError('pinFormat');
                        if (disable) {
                          await session.settings.clearPin();
                        } else {
                          await session.settings.setPin(pin);
                        }
                        session.unlocked = true;
                        session.enabled.value = !disable;
                        Get.back();
                        message('saved');
                      } catch (e) {
                        message(errorKey(e), error: true);
                      } finally {
                        busy.value = false;
                      }
                    },
              child: Text('save'.tr),
            ),
          ),
          TextButton(onPressed: () => Get.back(), child: Text('back'.tr)),
        ],
      ),
    );
  }
}

class FlexiblePinForm extends StatelessWidget {
  final List<Widget> children;
  const FlexiblePinForm({super.key, required this.children});
  @override
  Widget build(BuildContext context) => Flexible(
    child: SingleChildScrollView(
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    ),
  );
}
