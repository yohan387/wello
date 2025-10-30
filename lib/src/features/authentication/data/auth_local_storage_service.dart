import 'dart:convert';
import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';

/// Service for storing authentication and user data locally using SharedPreferences
class AuthLocalStorageService {
  static const String _keyAccessToken = 'welloo_access_token';
  static const String _keyRefreshToken = 'welloo_refresh_token';
  static const String _keyClient = 'welloo_client';

  final SharedPreferences _prefs;

  AuthLocalStorageService(this._prefs);

  // ========== Token Management ==========

  /// Save access and refresh tokens
  Future<void> saveTokens(String accessToken, String refreshToken) async {
    await _prefs.setString(_keyAccessToken, accessToken);
    await _prefs.setString(_keyRefreshToken, refreshToken);
    log('LocalStorage: Tokens saved');
  }

  /// Get access token
  Future<String?> getAccessToken() async {
    return _prefs.getString(_keyAccessToken);
  }

  /// Get refresh token
  Future<String?> getRefreshToken() async {
    return _prefs.getString(_keyRefreshToken);
  }

  /// Update only the access token (after refresh)
  Future<void> updateAccessToken(String newAccessToken) async {
    await _prefs.setString(_keyAccessToken, newAccessToken);
    log('LocalStorage: Access token updated');
  }

  // ========== Client Management ==========

  /// Save client data (includes wallet)
  Future<void> saveClient(Client client) async {
    final jsonString = json.encode(client.toJson());
    await _prefs.setString(_keyClient, jsonString);
    log('LocalStorage: Client saved (${client.fullName})');
  }

  /// Get stored client
  Future<Client?> getClient() async {
    final jsonString = _prefs.getString(_keyClient);
    if (jsonString == null) return null;

    try {
      final jsonData = json.decode(jsonString) as Map<String, dynamic>;
      return Client(
        nom: jsonData['nom'] as String,
        prenoms: jsonData['prenoms'] as String,
        isKycOk: jsonData['isKycOk'] as bool,
        wallet: Wallet.fromJson(jsonData['wallet'] as Map<String, dynamic>),
      );
    } catch (e) {
      log('LocalStorage: Error parsing client: $e');
      return null;
    }
  }

  /// Get wallet (helper method)
  Future<Wallet?> getWallet() async {
    final client = await getClient();
    return client?.wallet;
  }

  // ========== Registration Status ==========

  /// Check if user is registered (client exists)
  Future<bool> isUserRegistered() async {
    final client = await getClient();
    return client != null;
  }

  // ========== Clear All Data ==========

  /// Clear all stored data (for logout)
  Future<void> clear() async {
    await _prefs.remove(_keyAccessToken);
    await _prefs.remove(_keyRefreshToken);
    await _prefs.remove(_keyClient);
    log('LocalStorage: All data cleared');
  }
}
