// ignore: deprecated_member_use
import 'package:flutter/material.dart';
// ignore: deprecated_member_use
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sakani_manager/core/locale/strings.dart';
import 'package:sakani_manager/core/services/session_service.dart';
import 'package:sakani_manager/features/settings/domain/entities/preferences.dart';
import 'package:sakani_manager/features/settings/domain/repositories/settings_repository.dart';
import 'package:sakani_manager/routes/app_pages.dart';

class MemoryPreferences extends Fake implements SettingsRepository {
  String lang = 'en';
  bool night = false;
  @override
  Preferences read() => Preferences(lang, night);
  @override
  Future<void> language(String value) async {
    lang = value;
  }

  @override
  Future<void> dark(bool value) async {
    night = value;
  }
}

// Get.updateLocale requests a warm-up frame during reassembly. Queue that frame
// for the tester instead of re-entering a fake-async pump in its microtasks.
class LocaleTestBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  void scheduleWarmUpFrame() => scheduleFrame();
}

void main() {
  LocaleTestBinding();
  testWidgets(
    'Settings changes theme, language and direction; PIN dialog fits keyboard',
    (t) async {
      final repo = MemoryPreferences();
      Get.testMode = true;
      Get.put<SettingsRepository>(repo, permanent: true);
      Get.put(SessionService(repo), permanent: true);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        GetMaterialApp(
          locale: const Locale('en'),
          translations: Strings(),
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: ThemeMode.light,
          // ignore: deprecated_member_use
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [Locale('ar'), Locale('en')],
          initialRoute: '/settings',
          getPages: AppPages.pages,
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.byType(Switch));
      await t.pumpAndSettle();
      expect(repo.night, true);
      expect(
        Theme.of(t.element(find.byType(Switch))).brightness,
        Brightness.dark,
      );
      await t.tap(find.text('Language'));
      await t.pumpAndSettle();
      await t.tap(find.text('العربية'));
      await t.idle();
      await t.pumpAndSettle();
      expect(repo.lang, 'ar');
      expect(find.text('الإعدادات'), findsOneWidget);
      expect(
        Directionality.of(t.element(find.text('الإعدادات'))),
        TextDirection.rtl,
      );
      await t.tap(find.text('تعيين رمز الدخول'));
      await t.pumpAndSettle();
      t.view.viewInsets = const FakeViewPadding(bottom: 230);
      addTearDown(t.view.resetViewInsets);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      Get.reset();
      await t.pump();
    },
  );
}
