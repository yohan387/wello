import 'dart:convert';
import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';

/// Service for storing client and wallet data locally using SharedPreferences
/// Handles persistence of user-related information
class ClientLocalStorageService {
  static const String _keyClient = 'welloo_client';

  final SharedPreferences _prefs;

  ClientLocalStorageService({required SharedPreferences prefs})
      : _prefs = prefs;

  // ========== Client Management ==========

  /// Save client data (includes wallet)
  Future<void> saveClient(Client client) async {
    final jsonString = json.encode(client.toJson());
    await _prefs.setString(_keyClient, jsonString);
    log('ClientLocalStorage: Client saved (${client.fullName})');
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
      log('ClientLocalStorage: Error parsing client: $e');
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

  // ========== Clear Client Data ==========

  /// Clear client data
  Future<void> clear() async {
    await _prefs.remove(_keyClient);
    log('ClientLocalStorage: Client data cleared');
  }
}
