// GetX 4 uses the Flutter SDK's Material types for its navigator and themes.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/services/session_service.dart';
import 'app_routes.dart';

// The unlock route itself has no guard, so a locked session cannot redirect recursively.
class PinGuard extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) => Get.find<SessionService>().locked
      ? const RouteSettings(name: AppRoutes.pin)
      : null;
}
