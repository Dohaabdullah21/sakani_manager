import 'dart:io';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:sakani_manager/core/services/storage_service.dart';
import 'package:sakani_manager/core/services/session_service.dart';
import 'package:sakani_manager/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:sakani_manager/features/settings/data/datasources/pin_vault.dart';
import 'package:sakani_manager/routes/pin_guard.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Preferences persist and PIN guards both protected routes until verified',
    () async {
      final tmp = await Directory.systemTemp.createTemp();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => tmp.path,
          );
      GetStorage('sakani', tmp.path);
      final storage = await StorageService().init();
      FlutterSecureStorage.setMockInitialValues({});
      const secure = FlutterSecureStorage();
      final repo = SettingsRepositoryImpl(
        storage,
        PinVault(secure),
        () async {},
      );
      expect(repo.read().language, 'ar');
      await repo.language('en');
      await repo.dark(true);
      await storage.box.queue.add(() async => true);
      final disk = jsonDecode(
        await File('${tmp.path}/sakani.gs').readAsString(),
      );
      expect(disk['language'], 'en');
      expect(disk['dark'], true);
      await repo.setPin('1042');
      expect(await secure.read(key: PinVault.key), isNot(contains('1042.')));
      final session = Get.put(SessionService(repo));
      await session.init();
      final guard = PinGuard();
      for (final path in ['/home', '/settings']) {
        expect(guard.redirect(path)?.name, '/pin');
      }
      expect(await session.unlock('0000'), false);
      expect(await session.unlock('1042'), true);
      expect(guard.redirect('/home'), isNull);
      await repo.setPin('5511');
      expect(await repo.verify('1042'), false);
      expect(await repo.verify('5511'), true);
      await repo.clearPin();
      expect(await repo.hasPin(), false);
      Get.reset();
    },
  );
}
