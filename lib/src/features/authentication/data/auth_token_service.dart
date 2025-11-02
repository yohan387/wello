import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/shared/data/i_auth_token_service.dart';

class AuthTokenService implements IAuthTokenService {
  static const String _keyAccessToken = 'welloo_access_token';
  static const String _keyRefreshToken = 'welloo_refresh_token';
  static const String _baseUrl = 'https://api-main-dev.finapay.net';

  final SharedPreferences _prefs;
  final http.Client _httpClient;

  AuthTokenService({
    required SharedPreferences prefs,
    required http.Client httpClient,
  }) : _prefs = prefs,
       _httpClient = httpClient;

  @override
  Future<String> getAccessToken() async {
    try {
      final token = _prefs.getString(_keyAccessToken);

      if (token == null || token.isEmpty) {
        log('AuthTokenService: No access token found');
        throw const AuthenticationException(
          message: 'Aucun token d\'accès trouvé',
          context: 'AuthTokenService.getAccessToken',
        );
      }

      return token;
    } catch (e, stackTrace) {
      if (e is AuthenticationException) rethrow;

      log('AuthTokenService: Error getting access token: $e');
      throw CacheException(
        message: 'Erreur lors de la récupération du token',
        error: e,
        stackTrace: stackTrace,
        context: 'AuthTokenService.getAccessToken',
      );
    }
  }

  @override
  Future<bool> refreshTokens() async {
    try {
      final refreshToken = _prefs.getString(_keyRefreshToken);

      if (refreshToken == null || refreshToken.isEmpty) {
        log('AuthTokenService: No refresh token found');
        return false;
      }

      log('AuthTokenService: Refreshing tokens...');

      // Appel à l'API de refresh
      final response = await _httpClient.get(
        Uri.parse('$_baseUrl/api/refresh_token/$refreshToken'),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        final newAccessToken = data['access_token'] as String?;
        final newRefreshToken = data['refresh_token'] as String?;

        if (newAccessToken == null || newRefreshToken == null) {
          log('AuthTokenService: Invalid refresh response format');
          return false;
        }

        // Sauvegarder les nouveaux tokens
        await _prefs.setString(_keyAccessToken, newAccessToken);
        await _prefs.setString(_keyRefreshToken, newRefreshToken);

        log('AuthTokenService: Tokens refreshed successfully');
        return true;
      } else {
        log('AuthTokenService: Token refresh failed with status ${response.statusCode}');
        return false;
      }
    } catch (e) {
      log('AuthTokenService: Error refreshing tokens: $e');
      return false;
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
}
