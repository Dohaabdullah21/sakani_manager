// GetMaterialApp uses SDK Material widget types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sakani_manager/core/locale/strings.dart';
import 'package:sakani_manager/core/services/rental_catalog.dart';
import 'package:sakani_manager/core/services/session_service.dart';
import 'package:sakani_manager/features/settings/domain/repositories/settings_repository.dart';
import 'package:sakani_manager/features/home/domain/repositories/dashboard_repository.dart';
import 'package:sakani_manager/features/home/presentation/controllers/home_controller.dart';
import 'package:sakani_manager/features/home/presentation/screens/home_screen.dart';
import 'package:sakani_manager/routes/app_pages.dart';

class EmptyCatalog extends Fake implements RentalCatalog {
  @override
  Future<Snapshot> load() async => {
    'properties': [],
    'tenants': [],
    'contracts': [],
    'payments': [],
  };
}

class PreferencesStub extends Fake implements SettingsRepository {}

class EmptyDashboard implements DashboardRepository {
  @override
  Future<RecordData> totals() async => {
    'properties': 0,
    'tenants': 0,
    'active': 0,
    'revenue': 0,
  };
}

void main() {
  testWidgets(
    'Splash opens dashboard, navigation opens empty apartments and one add action on a narrow screen',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      Get.testMode = true;
      Get.put<RentalCatalog>(EmptyCatalog(), permanent: true);
      Get.put(SessionService(PreferencesStub()), permanent: true);
      final pages = [
        for (final page in AppPages.pages)
          if (page.name != '/home') page,
        GetPage(
          name: '/home',
          page: () => const HomeScreen(),
          binding: BindingsBuilder(
            () => Get.lazyPut(() => HomeController(EmptyDashboard())),
          ),
        ),
      ];
      await t.pumpWidget(
        GetMaterialApp(
          locale: const Locale('en'),
          translations: Strings(),
          initialRoute: '/splash',
          getPages: pages,
        ),
      );
      await t.pumpAndSettle();
      expect(Get.currentRoute, '/home');
      expect(find.text('Rent collected'), findsOneWidget);
      expect(find.textContaining('Flutter Demo'), findsNothing);
      expect(t.takeException(), isNull);
      await t.tap(find.byIcon(Icons.apartment).last);
      await t.pumpAndSettle();
      expect(Get.currentRoute, '/properties');
      expect(find.text('No records yet.'), findsOneWidget);
      expect(find.text('Add apartment'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
      await t.tap(find.text('Add apartment'));
      await t.pumpAndSettle();
      expect(find.byType(TextFormField), findsWidgets);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      Get.reset();
      await t.pump();
    },
  );
}
