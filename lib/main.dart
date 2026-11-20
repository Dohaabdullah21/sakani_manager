// GetX 4 uses the Flutter SDK's Material types for its navigator and themes.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'core/database/rental_store.dart';
import 'core/services/storage_service.dart';
import 'core/services/session_service.dart';
import 'core/locale/strings.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/domain/entities/preferences.dart';
import 'features/settings/domain/repositories/settings_repository.dart';
import 'features/settings/data/repositories/settings_repository_impl.dart';
import 'features/settings/data/datasources/pin_vault.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';
import 'routes/initial_binding.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final storage = await Get.putAsync<StorageService>(
      () => StorageService().init(),
      permanent: true,
    );
    final db = Get.put(await RentalStore.open(), permanent: true);
    final settings = Get.put<SettingsRepository>(
      SettingsRepositoryImpl(
        storage,
        PinVault(const FlutterSecureStorage()),
        db.demo,
      ),
      permanent: true,
    );
    final session = Get.put(SessionService(settings), permanent: true);
    await session.init();
    runApp(MyApp(settings.read()));
  } catch (e) {
    runApp(
      GetMaterialApp(
        translations: Strings(),
        locale: Get.deviceLocale ?? const Locale('ar'),
        fallbackLocale: const Locale('en'),
        home: Builder(
          builder: (ctx) =>
              Scaffold(body: Center(child: Text('startupError'.tr))),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  final Preferences prefs;
  const MyApp(this.prefs, {super.key});
  @override
  Widget build(BuildContext context) => GetMaterialApp(
    title: 'Sakani',
    debugShowCheckedModeBanner: false,
    translations: Strings(),
    locale: Locale(prefs.language),
    supportedLocales: const [Locale('ar'), Locale('en')],
    fallbackLocale: const Locale('en'),
    // GetMaterialApp expects SDK Material localizations.
    // ignore: deprecated_member_use
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: AppTheme.make(false),
    darkTheme: AppTheme.make(true),
    themeMode: prefs.dark ? ThemeMode.dark : ThemeMode.light,
    initialBinding: InitialBinding(),
    initialRoute: AppRoutes.splash,
    getPages: AppPages.pages,
    unknownRoute: AppPages.unknown,
  );
}
