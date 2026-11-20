import 'dart:async';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sakani_manager/core/locale/strings.dart';
import 'package:sakani_manager/core/services/rental_catalog.dart';
import 'package:sakani_manager/core/services/session_service.dart';
import 'package:sakani_manager/features/settings/domain/repositories/settings_repository.dart';
import 'package:sakani_manager/routes/app_pages.dart';

class TestPreferences extends Fake implements SettingsRepository {}

class PaymentCatalog extends Fake implements RentalCatalog {
  final gate = Completer<void>();
  int calls = 0;
  final Snapshot snapshot = {
    'properties': [
      {'id': 1, 'apartment_code': '1_1'},
    ],
    'tenants': [
      {'id': 1, 'full_name': 'Test Tenant'},
    ],
    'contracts': [
      {'id': 1, 'tenant_id': 1, 'property_id': 1},
    ],
    'payments': [],
  };
  @override
  Future<Snapshot> load() async => Map.of(snapshot);
  @override
  Future<void> save(String kind, RecordData values, {int? id}) async {
    calls++;
    await gate.future;
    snapshot['payments']!.add({...values, 'id': 1});
  }
}

void main() {
  testWidgets(
    'Transfer reference, single concurrent save and collection refresh',
    (t) async {
      final catalog = PaymentCatalog();
      Get.testMode = true;
      Get.put<RentalCatalog>(catalog, permanent: true);
      Get.put(SessionService(TestPreferences()), permanent: true);
      await t.pumpWidget(
        GetMaterialApp(
          translations: Strings(),
          locale: const Locale('en'),
          initialRoute: '/payments',
          getPages: AppPages.pages,
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Record payment'));
      await t.pumpAndSettle();
      expect(find.text('Transfer transaction number (optional)'), findsNothing);
      await t.tap(find.text('Cash'));
      await t.pumpAndSettle();
      await t.tap(find.text('Bank transfer').last);
      await t.pumpAndSettle();
      expect(
        find.text('Transfer transaction number (optional)'),
        findsOneWidget,
      );
      await t.tap(find.byType(DropdownButtonFormField<Object>).first);
      await t.pumpAndSettle();
      await t.tap(find.textContaining('1_1').last);
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextFormField).first, '12500');
      await t.enterText(find.byType(TextFormField).at(1), 'Y123');
      final save = find.widgetWithText(FilledButton, 'Save');
      await t.ensureVisible(save);
      await t.pumpAndSettle();
      await t.tap(save);
      await t.tap(save);
      expect(catalog.calls, 1);
      catalog.gate.complete();
      await t.pumpAndSettle();
      expect(catalog.snapshot['payments']!.single['reference_number'], 'Y123');
      expect(find.text('Total payments received'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pump(const Duration(seconds: 4));
      await t.pumpAndSettle();
      await t.pumpWidget(const SizedBox());
      Get.reset();
      await t.pump();
    },
  );
}
