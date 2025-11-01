import 'dart:convert';
import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/features/authentication/data/i_client_local_storage_service.dart';
import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';

class ClientLocalStorageService implements IClientLocalStorageService {
  static const String _keyClient = 'welloo_client';

  final SharedPreferences _prefs;

  ClientLocalStorageService({required SharedPreferences prefs})
    : _prefs = prefs;

  @override
  Future<void> saveClient(Client client) async {
    try {
      final jsonString = json.encode(client.toJson());
      await _prefs.setString(_keyClient, jsonString);
      log('ClientLocalStorage: Client saved (${client.fullName})');
    } catch (e, stackTrace) {
      log('ClientLocalStorage: Error saving client: $e');
      throw CacheException(
        message: 'Erreur lors de la sauvegarde du client',
        error: e,
        stackTrace: stackTrace,
        context: 'ClientLocalStorageService.saveClient',
      );
    }
  }

  @override
  Future<Client?> getClient() async {
    try {
      final jsonString = _prefs.getString(_keyClient);
      if (jsonString == null) return null;

      final jsonData = json.decode(jsonString) as Map<String, dynamic>;
      return Client(
        nom: jsonData['nom'] as String,
        prenoms: jsonData['prenoms'] as String,
        isKycOk: jsonData['isKycOk'] as bool,
        wallet: Wallet.fromJson(jsonData['wallet'] as Map<String, dynamic>),
      );
    } catch (e, stackTrace) {
      log('ClientLocalStorage: Error parsing client: $e');
      throw CacheException(
        message: 'Erreur lors de la récupération du client',
        error: e,
        stackTrace: stackTrace,
        context: 'ClientLocalStorageService.getClient',
      );
    }
  }

  @override
  Future<Wallet?> getWallet() async {
    try {
      final client = await getClient();
      return client?.wallet;
    } catch (e, stackTrace) {
      log('ClientLocalStorage: Error getting wallet: $e');
      throw CacheException(
        message: 'Erreur lors de la récupération du wallet',
        error: e,
        stackTrace: stackTrace,
        context: 'ClientLocalStorageService.getWallet',
      );
    }
  }

  @override
  Future<bool> isUserRegistered() async {
    try {
      final client = await getClient();
      return client != null;
    } catch (e) {
      log('ClientLocalStorage: Error checking registration: $e');
      return false;
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _prefs.remove(_keyClient);
      log('ClientLocalStorage: Client data cleared');
    } catch (e, stackTrace) {
      log('ClientLocalStorage: Error clearing client data: $e');
      throw CacheException(
        message: 'Erreur lors de la suppression des données client',
        error: e,
        stackTrace: stackTrace,
        context: 'ClientLocalStorageService.clear',
      );
    }
  }
}
