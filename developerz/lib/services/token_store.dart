import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the session token in the Keychain on iOS and the Keystore on Android.
class TokenStore {
  static const _key = 'token';
  static const _storage = FlutterSecureStorage();

  const TokenStore();

  Future<String?> read() => _storage.read(key: _key);

  Future<void> write(String token) => _storage.write(key: _key, value: token);

  Future<void> clear() => _storage.delete(key: _key);
}
