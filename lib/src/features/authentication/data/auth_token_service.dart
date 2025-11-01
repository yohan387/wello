import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welloo_sdk/src/core/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/features/authentication/data/i_auth_token_service.dart';

class AuthTokenService implements IAuthTokenService {
  static const String _keyAccessToken = 'welloo_access_token';
  static const String _keyRefreshToken = 'welloo_refresh_token';

  final SharedPreferences _prefs;

  AuthTokenService({
    required SharedPreferences prefs,
  }) : _prefs = prefs;

  @override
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
    } catch (e, stackTrace) {
      log('AuthTokenService: Error getting access token: $e');
      throw CacheException(
        message: 'Erreur lors de la récupération du token',
        error: e,
        stackTrace: stackTrace,
        context: 'AuthTokenService.getValidAccessToken',
      );
    }
  }

  @override
  Future<String?> getRefreshToken() async {
    try {
      return _prefs.getString(_keyRefreshToken);
    } catch (e, stackTrace) {
      log('AuthTokenService: Error getting refresh token: $e');
      throw CacheException(
        message: 'Erreur lors de la récupération du refresh token',
        error: e,
        stackTrace: stackTrace,
        context: 'AuthTokenService.getRefreshToken',
      );
    }
  }

  @override
  Future<void> updateAccessToken(String newAccessToken) async {
    try {
      await _prefs.setString(_keyAccessToken, newAccessToken);
      log('AuthTokenService: Access token updated');
    } catch (e, stackTrace) {
      log('AuthTokenService: Error updating access token: $e');
      throw CacheException(
        message: 'Erreur lors de la mise à jour du token',
        error: e,
        stackTrace: stackTrace,
        context: 'AuthTokenService.updateAccessToken',
      );
    }
  }

  @override
  Future<void> saveTokens(String accessToken, String refreshToken) async {
    try {
      await _prefs.setString(_keyAccessToken, accessToken);
      await _prefs.setString(_keyRefreshToken, refreshToken);
      log('AuthTokenService: Tokens saved');
    } catch (e, stackTrace) {
      log('AuthTokenService: Error saving tokens: $e');
      throw CacheException(
        message: 'Erreur lors de la sauvegarde des tokens',
        error: e,
        stackTrace: stackTrace,
        context: 'AuthTokenService.saveTokens',
      );
    }
  }

  @override
  Future<void> clearTokens() async {
    try {
      await _prefs.remove(_keyAccessToken);
      await _prefs.remove(_keyRefreshToken);
      log('AuthTokenService: Tokens cleared');
    } catch (e, stackTrace) {
      log('AuthTokenService: Error clearing tokens: $e');
      throw CacheException(
        message: 'Erreur lors de la suppression des tokens',
        error: e,
        stackTrace: stackTrace,
        context: 'AuthTokenService.clearTokens',
      );
    }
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
