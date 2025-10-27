import 'dart:convert';

import 'package:welloo_sdk/src/common/entities/wallet.dart';
import 'package:welloo_sdk/src/common/others/typedefs.dart';
import 'package:welloo_sdk/src/common/services/models/client_model.dart';

class WalletModel extends Wallet {
  const WalletModel({
    required super.id,
    super.token,
    super.phoneNumber,
    super.userId,
    super.currency,
    super.balance,
    super.isPublicWallet,
    required super.client,
  });

  Wallet toWallet() {
    return Wallet(
      id: id,
      token: token,
      phoneNumber: phoneNumber,
      userId: userId,
      currency: currency,
      balance: balance,
      isPublicWallet: isPublicWallet,
      client: client,
    );
  }

  Wallet toEntity() {
    return Wallet(
      id: id,
      token: token,
      phoneNumber: phoneNumber,
      userId: userId,
      currency: currency,
      balance: balance,
      isPublicWallet: isPublicWallet,
      client: client,
    );
  }

  factory WalletModel.fromRemoteJson({
    required DynamicMap json,
    required String token,
  }) {
    final num balance = json['wallet']['balance'] ?? 0.0;
    final correctFormatBalance = balance.toInt();
    final DynamicMap? clientJson = json['wallet']['client'];
    final model = WalletModel(
      id: json['wallet']['id'],
      token: token,
      phoneNumber: json['preferred_username'],
      userId: json['wallet']['id_user'],
      currency: json['wallet']['devise'],
      isPublicWallet: json['wallet']['type_wallet'] == "grand-public",
      balance: correctFormatBalance,
      client: clientJson == null || clientJson.isEmpty
          ? null
          : ClientModel.fromRemoteMap(clientJson),
    );

    return model;
  }

  DynamicMap _toLocalMap() {
    final ClientModel? clientModel = client != null
        ? ClientModel.fromClient(client!)
        : null;
    return <String, dynamic>{
      'id': id,
      'token': token,
      'phoneNumber': phoneNumber,
      'userId': userId,
      'currency': currency,
      'balance': balance,
      'isPublicWallet': isPublicWallet,
      'serviceKey': serviceKey,
      'client': clientModel?.toLocalMap(),
    };
  }

  factory WalletModel._fromMap(DynamicMap map) {
    return WalletModel(
      id: map['id'] as String,
      token: map['token'] as String,
      phoneNumber: map['phoneNumber'] as String,
      userId: map['userId'] as String,
      currency: map['currency'] as String,
      balance: map['balance'] as int,
      isPublicWallet: map['isPublicWallet'],
      client: map['client'] == null
          ? null
          : ClientModel.fromLocalMap(map['client'] as DynamicMap),
    );
  }

  factory WalletModel.fromQrCodeRemoteMapResponse(DynamicMap json) {
    return WalletModel(
      id: "",
      token: null,
      phoneNumber: json['wallet_phone_number'] ?? json['phone_number'],
      isPublicWallet: json['type_wallet'] == "grand-public",
      client: json['client'] != null
          ? ClientModel.fromRemoteMap(json['client'])
          : null,
    );
  }

  String toLocalJson() => json.encode(_toLocalMap());

  factory WalletModel.fromLocalJson(String source) =>
      WalletModel._fromMap(json.decode(source) as DynamicMap);
}
