// GetX 4 uses the Flutter SDK's Material types for its navigator and themes.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../errors/rule_error.dart';

String errorKey(Object e) => e is RuleError
    ? e.key
    : e is FormatException
    ? 'invalidDate'
    : 'failure';
void message(String key, {bool error = false}) => Get.snackbar(
  (error ? 'attention' : 'sakani').tr,
  key.tr,
  snackPosition: SnackPosition.TOP,
);
Future<bool> confirm(String key) async =>
    (await Get.dialog<bool>(
      AlertDialog(
        title: Text(key.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('back'.tr),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: Text('confirm'.tr),
          ),
        ],
      ),
    )) ??
    false;
