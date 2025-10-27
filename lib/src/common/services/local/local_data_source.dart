import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welloo_sdk/src/common/services/models/contact_model.dart';

import 'package:welloo_sdk/src/common/services/models/wallet_model.dart';

abstract interface class ILocaDataSource {
  Future<void> setClientWalletInfos(WalletModel walletInfos);
  Future<WalletModel> getClientWalletInfos();
  Future<void> deleteExistingClientWalletInfos();
  Future<void> setDepositFavoriteContact(ContactModel contact);
  Future<List<ContactModel>> getDepositFavoritesContacts();

  Future<void> setTranfertFavoriteContact(ContactModel contact);
  Future<List<ContactModel>> getTransfertFavoriteContact();
  Future<void> setLocalQrData(String data);
  Future<String?> getLocalQrData();
}

class LocaDataSource extends ILocaDataSource {
  final SharedPreferences _prefs;

  LocaDataSource(this._prefs);

  /// Supprimer les infos du wallet
  @override
  Future<void> deleteExistingClientWalletInfos() async {
    await _prefs.remove(PrefsKeys.clientWalletInfos);
  }

  /// Récupérer les infos du wallet
  @override
  Future<WalletModel> getClientWalletInfos() async {
    final data = _prefs.getString(PrefsKeys.clientWalletInfos);
    if (data == null) {
      throw Exception("Aucune donnée wallet trouvée");
    }
    return WalletModel.fromLocalJson(jsonDecode(data));
  }

  /// Sauvegarder les infos du wallet
  @override
  Future<void> setClientWalletInfos(WalletModel walletInfos) async {
    await _prefs.setString(
      PrefsKeys.clientWalletInfos,
      jsonEncode(walletInfos.toLocalJson()),
    );
  }

  /// Récupérer le contact favori dépôt
  @override
  Future<List<ContactModel>> getDepositFavoritesContacts() async {
    final data = _prefs.getString(PrefsKeys.depositFavoriteContact);
    if (data == null) return [];
    return [ContactModel.fromJson(jsonDecode(data))];
  }

  /// Sauvegarder le contact favori dépôt
  @override
  Future<void> setDepositFavoriteContact(ContactModel contact) async {
    await _prefs.setString(
      PrefsKeys.depositFavoriteContact,
      jsonEncode(contact.toJson()),
    );
  }

  /// Récupérer les contacts favoris transfert
  @override
  Future<List<ContactModel>> getTransfertFavoriteContact() async {
    final data = _prefs.getStringList(PrefsKeys.transfertFavoriteContacts);
    if (data == null) return [];
    return data.map((e) => ContactModel.fromJson(jsonDecode(e))).toList();
  }

  /// Sauvegarder un contact favori transfert
  @override
  Future<void> setTranfertFavoriteContact(ContactModel contact) async {
    final List<String> data =
        _prefs.getStringList(PrefsKeys.transfertFavoriteContacts) ?? [];

    // Supprimer si déjà existant
    data.removeWhere(
      (e) => ContactModel.fromJson(jsonDecode(e)).number == contact.number,
    );

    // Ajouter le nouveau
    data.add(jsonEncode(contact.toJson()));

    // Limiter à 5
    if (data.length > 5) {
      data.removeAt(0);
    }

    await _prefs.setStringList(PrefsKeys.transfertFavoriteContacts, data);
  }

  /// Sauvegarder un QR local
  @override
  Future<void> setLocalQrData(String data) async {
    await _prefs.setString(PrefsKeys.localQrData, data);
  }

  /// Récupérer un QR local
  @override
  Future<String?> getLocalQrData() async {
    return _prefs.getString(PrefsKeys.localQrData);
  }
}

class PrefsKeys {
  static const String clientWalletInfos = 'clientWalletInfos';
  static const String depositFavoriteContact = 'depositFavoriteContact';
  static const String transfertFavoriteContacts = 'transfertFavoriteContacts';
  static const String localQrData = 'localQrData';
}
