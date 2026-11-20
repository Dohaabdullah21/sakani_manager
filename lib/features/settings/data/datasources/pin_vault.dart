import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinVault {
  final FlutterSecureStorage storage;
  PinVault(this.storage);
  static const key = 'sakani.pin.v1';
  final algorithm = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 120000,
    bits: 256,
  );
  Future<List<int>> derive(String pin, List<int> salt) async =>
      (await algorithm.deriveKey(
        secretKey: SecretKey(utf8.encode(pin)),
        nonce: salt,
      )).extractBytes();
  Future<bool> enabled() async => (await storage.read(key: key)) != null;
  Future<void> write(String pin) async {
    final rng = Random.secure(),
        salt = List<int>.generate(16, (_) => rng.nextInt(256));
    await storage.write(
      key: key,
      value: '${base64Encode(salt)}.${base64Encode(await derive(pin, salt))}',
    );
  }

  Future<bool> verify(String pin) async {
    final data = (await storage.read(key: key))?.split('.');
    if (data == null || data.length != 2) return false;
    final actual = await derive(pin, base64Decode(data.first)),
        expected = base64Decode(data.last);
    if (actual.length != expected.length) return false;
    var diff = 0;
    for (var i = 0; i < actual.length; i++) {
      diff |= actual[i] ^ expected[i];
    }
    return diff == 0;
  }

  Future<void> clear() => storage.delete(key: key);
}
