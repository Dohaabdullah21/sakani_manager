import '../../domain/entities/preferences.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/pin_vault.dart';
import 'package:sakani_manager/core/services/storage_service.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final StorageService storage;
  final PinVault vault;
  final Future<void> Function() demo;
  SettingsRepositoryImpl(this.storage, this.vault, this.demo);
  @override
  Preferences read() => Preferences(
    storage.box.read<String>('language') ?? 'ar',
    storage.box.read<bool>('dark') ?? false,
  );
  @override
  Future<void> language(String value) => storage.box.write('language', value);
  @override
  Future<void> dark(bool value) => storage.box.write('dark', value);
  @override
  Future<bool> hasPin() => vault.enabled();
  @override
  Future<bool> verify(String pin) => vault.verify(pin);
  @override
  Future<void> setPin(String pin) => vault.write(pin);
  @override
  Future<void> clearPin() => vault.clear();
  @override
  Future<void> addDemo() => demo();
}
