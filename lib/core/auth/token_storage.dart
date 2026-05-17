import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists JWT tokens securely using the platform keychain/keystore.
class TokenStorage {
  static const _storage = FlutterSecureStorage();
  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';

  /// Reads the stored access token, or null if none.
  static Future<String?> getAccessToken() => _storage.read(key: _accessKey);

  /// Reads the stored refresh token, or null if none.
  static Future<String?> getRefreshToken() => _storage.read(key: _refreshKey);

  /// Persists both tokens after a successful login or token refresh.
  static Future<void> save(String access, String refresh) async {
    await _storage.write(key: _accessKey, value: access);
    await _storage.write(key: _refreshKey, value: refresh);
  }

  /// Removes all tokens — call on logout or session expiry.
  static Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}
