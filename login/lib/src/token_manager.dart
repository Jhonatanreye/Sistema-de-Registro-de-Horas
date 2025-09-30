// Implementación temporal sin shared_preferences
class TokenManager {
  static const String _tokenKey = 'auth_token';
  static String? _cachedToken;

  static Future<String?> getToken() async {
    return _cachedToken;
  }

  static Future<void> saveToken(String token) async {
    _cachedToken = token;
  }

  static Future<void> removeToken() async {
    _cachedToken = null;
  }
} 