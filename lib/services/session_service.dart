import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessionService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<bool> isLoggedIn() async {
    return _storage.containsKey(key: 'Token');
  }

  static Future<String> getAuthToken() async {
    return await _storage.read(key: 'Token') ?? "";
  }

  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: 'RefreshToken');
  }

  static Future<void> setTokens(String token, String refreshToken) async {
    await _storage.write(key: 'Token', value: token);
    await _storage.write(key: 'RefreshToken', value: refreshToken);
  }

  static Future<void> deleteTokens() async {
    await _storage.delete(key: 'Token');
    await _storage.delete(key: 'RefreshToken');
  }
}
