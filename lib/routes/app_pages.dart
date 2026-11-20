// GetX 4 uses the Flutter SDK's Material types for its navigator and themes.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app_routes.dart';
import 'pin_guard.dart';
import '../features/splash/presentation/screens/splash_screen.dart';
import '../features/splash/presentation/bindings/splash_binding.dart';
import '../features/pin/presentation/screens/pin_screen.dart';
import '../features/pin/presentation/bindings/pin_binding.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/home/presentation/bindings/home_binding.dart';
import '../features/properties/presentation/screens/property_screen.dart';
import '../features/properties/presentation/bindings/property_binding.dart';
import '../features/tenants/presentation/screens/tenant_screen.dart';
import '../features/tenants/presentation/bindings/tenant_binding.dart';
import '../features/contracts/presentation/screens/lease_screen.dart';
import '../features/contracts/presentation/bindings/lease_binding.dart';
import '../features/payments/presentation/screens/payment_screen.dart';
import '../features/payments/presentation/bindings/payment_binding.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/settings/presentation/bindings/settings_binding.dart';
import '../features/about/presentation/screens/about_screen.dart';

import '../features/about/presentation/controllers/about_controller.dart';

class AppPages {
  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.pin,
      page: () => const PinScreen(),
      binding: PinBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      binding: HomeBinding(),
      middlewares: [PinGuard()],
    ),
    GetPage(
      name: AppRoutes.properties,
      page: () => const PropertyScreen(),
      binding: PropertyBinding(),
      middlewares: [PinGuard()],
    ),
    GetPage(
      name: AppRoutes.tenants,
      page: () => const TenantScreen(),
      binding: TenantBinding(),
      middlewares: [PinGuard()],
    ),
    GetPage(
      name: AppRoutes.contracts,
      page: () => const LeaseScreen(),
      binding: LeaseBinding(),
      middlewares: [PinGuard()],
    ),
    GetPage(
      name: AppRoutes.payments,
      page: () => const PaymentScreen(),
      binding: PaymentBinding(),
      middlewares: [PinGuard()],
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsScreen(),
      binding: SettingsBinding(),
      middlewares: [PinGuard()],
    ),
    GetPage(
      name: AppRoutes.about,
      page: () => const AboutScreen(),
      binding: BindingsBuilder(() => Get.lazyPut(() => AboutController())),
      middlewares: [PinGuard()],
    ),
  ];
  static final unknown = GetPage(
    name: '/404',
    page: () => Scaffold(
      appBar: AppBar(title: const Text('404')),
      body: Center(
        child: TextButton(
          onPressed: () => Get.offAllNamed('/home'),
          child: Text('unknown'.tr),
        ),
      ),
    ),
  );
}
