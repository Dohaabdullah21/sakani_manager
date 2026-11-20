// GetX 4 uses the Flutter SDK's Material types for its navigator and themes.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/pin_controller.dart';

class PinScreen extends GetView<PinController> {
  const PinScreen({super.key});
  @override
  Widget build(BuildContext context) {
    var input = '';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(32),
            children: [
              const Icon(Icons.lock_outline, size: 56),
              Text(
                'unlock'.tr,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              TextField(
                obscureText: true,
                keyboardType: TextInputType.number,
                onChanged: (v) => input = v,
                onSubmitted: controller.unlock,
                decoration: InputDecoration(labelText: 'pin'.tr),
              ),
              const SizedBox(height: 16),
              Obx(
                () => FilledButton(
                  onPressed: controller.busy.value
                      ? null
                      : () => controller.unlock(input),
                  child: Text('unlock'.tr),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
