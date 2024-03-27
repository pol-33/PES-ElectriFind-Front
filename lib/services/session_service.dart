
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:electrifind/services/base_service.dart';

class SessionService extends BaseService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static Future<bool> isLoggedIn() {
    return _storage.containsKey(key: 'Token');
  }

  static Future<String> getAuthToken() async {
    return await _storage.read(key: 'Token') ?? "";
  }

  static Future<String?> getRefreshToken() {
    return _storage.read(key: 'RefreshToken');
  }

  static void setTokens(String token, String refreshToken) {
    _storage.write(key: 'Token', value: token);
    _storage.write(key: 'RefreshToken', value: refreshToken);
  }

  static void deleteTokens() {
    _storage.delete(key: 'Token');
    _storage.delete(key: 'RefreshToken');
  }
}