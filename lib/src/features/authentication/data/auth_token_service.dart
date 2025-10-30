import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing authentication tokens
/// This is a lower-level service that can be used by multiple repositories
/// Handles token storage, retrieval, and auto-refresh logic
class AuthTokenService {
  static const String _keyAccessToken = 'welloo_access_token';
  static const String _keyRefreshToken = 'welloo_refresh_token';

  final SharedPreferences _prefs;

  AuthTokenService({
    required SharedPreferences prefs,
  }) : _prefs = prefs;

  /// Get valid access token
  /// Returns the access token if valid, or refreshes it if expired
  /// Returns empty string if no token exists
  Future<String> getValidAccessToken() async {
    try {
      final token = _prefs.getString(_keyAccessToken);

      if (token == null || token.isEmpty) {
        log('AuthTokenService: No access token found');
        return '';
      }

      // TODO: Implement token expiration check and auto-refresh
      // For now, return the token as-is
      // Future implementation:
      // if (_isTokenExpired(token)) {
      //   log('AuthTokenService: Token expired, refreshing...');
      //   final refreshToken = _prefs.getString(_keyRefreshToken);
      //   if (refreshToken == null || refreshToken.isEmpty) {
      //     log('AuthTokenService: No refresh token found');
      //     return '';
      //   }
      //
      //   // Call refresh endpoint
      //   final newToken = await _refreshToken(refreshToken);
      //   await updateAccessToken(newToken);
      //   return newToken;
      // }

      return token;
    } catch (e) {
      log('AuthTokenService: Error getting access token: $e');
      return '';
    }
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    return _prefs.getString(_keyRefreshToken);
  }

  /// Update access token (after refresh)
  Future<void> updateAccessToken(String newAccessToken) async {
    await _prefs.setString(_keyAccessToken, newAccessToken);
    log('AuthTokenService: Access token updated');
  }

  /// Save both access and refresh tokens
  Future<void> saveTokens(String accessToken, String refreshToken) async {
    await _prefs.setString(_keyAccessToken, accessToken);
    await _prefs.setString(_keyRefreshToken, refreshToken);
    log('AuthTokenService: Tokens saved');
  }

  /// Clear all tokens
  Future<void> clearTokens() async {
    await _prefs.remove(_keyAccessToken);
    await _prefs.remove(_keyRefreshToken);
    log('AuthTokenService: Tokens cleared');
  }

  // TODO: Implement token expiration check
  // bool _isTokenExpired(String token) {
  //   try {
  //     // Decode JWT token and check expiration
  //     final parts = token.split('.');
  //     if (parts.length != 3) return true;
  //
  //     final payload = json.decode(
  //       utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
  //     );
  //
  //     final exp = payload['exp'] as int?;
  //     if (exp == null) return true;
  //
  //     final expirationDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
  //     final now = DateTime.now();
  //
  //     // Consider token expired if less than 5 minutes remaining
  //     return expirationDate.difference(now).inMinutes < 5;
  //   } catch (e) {
  //     log('AuthTokenService: Error checking token expiration: $e');
  //     return true; // Consider expired if we can't parse it
  //   }
  // }

  // TODO: Implement token refresh
  // Future<String> _refreshToken(String refreshToken) async {
  //   // This would need AuthenticationRemoteDataSource
  //   // For now, throw an error
  //   throw UnimplementedError('Token refresh not yet implemented');
  // }
}
