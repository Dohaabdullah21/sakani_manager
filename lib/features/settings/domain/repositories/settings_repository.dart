import '../entities/preferences.dart';

abstract class SettingsRepository {
  Preferences read();
  Future<void> language(String value);
  Future<void> dark(bool value);
  Future<bool> hasPin();
  Future<bool> verify(String pin);
  Future<void> setPin(String pin);
  Future<void> clearPin();
  Future<void> addDemo();
}
