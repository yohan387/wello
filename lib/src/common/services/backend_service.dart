import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/common/entities/transaction_type.dart';
import 'package:welloo_sdk/src/common/entities/wallet.dart';
import 'package:welloo_sdk/src/common/others/enums.dart';
import 'package:welloo_sdk/src/common/interfaces/provider_meta_data.dart';
import 'package:welloo_sdk/src/common/others/mixins.dart';
import 'package:welloo_sdk/src/common/others/typedefs.dart';
import 'package:welloo_sdk/src/common/services/models/wallet_model.dart';

abstract class IWelloBackendService {
  Stream<TransactionStatus> getTransactionStatus(String transactionId);
  Future<List<ProviderMetaData>> getProvidersMetaData({
    required String token,
    required TransactionType transactionType,
  });
  Future<WalletModel> getClientWalletInfos(String token);
  Future<double> getClientBalance(String walletId);
}

class WelloBackendService with ApiMixin implements IWelloBackendService {
  static const _baserUrl = "https://api-main-dev.finapay.net";
  final http.Client _httpClient;

  WelloBackendService({http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  @override
  http.Client get httpClient => _httpClient;

  @override
  Stream<TransactionStatus> getTransactionStatus(String transactionId) async* {
    // Simulate a network call to get transaction status
    await Future.delayed(const Duration(seconds: 1));
    yield TransactionStatus.succeeded; // Assume the transaction is successful
  }

  @override
  Future<List<ProviderMetaData>> getProvidersMetaData({
    required String token,
    required TransactionType transactionType,
  }) async {
    late final String transactionTypeParams;
    switch (transactionType) {
      case DepositType():
        transactionTypeParams = "deposit";
        break;
      case WithdrawalType():
        transactionTypeParams = "withdrawal";
        break;
      case TransferType():
        transactionTypeParams = "paiement";
        break;
      case PaymentType():
        transactionTypeParams = "transfert";
        break;
      default:
        transactionTypeParams = "retrait_transfert";
    }
    return sendRequest(
      method: ApiMethod.get,
      token: token,
      url:
          "$_baserUrl/api/operateurs/groupe?type_transaction=$transactionTypeParams",
      responseHandler: (response) {
        DynamicMap jsonData = json.decode(utf8.decode(response));

        final List<ProviderMetaData> providers = [];

        for (var key in jsonData.keys) {
          final DynamicList providersList = jsonData[key] as List<dynamic>;
          for (var providerData in providersList) {
            providers.add(
              ProviderMetaData(
                name: providerData['code'],
                displayName: providerData['libelle'],
                fees: providerData['frais'] != null
                    ? providerData['frais'] / 100
                    : 0,
                commission: providerData['commission'] != null
                    ? providerData['type_frais'] == "pourcentage"
                          ? providerData['commission'] / 100
                          : providerData['commission']
                    : 0,
                isAvailable: providerData['is_available'] ?? false,
                usePercentageForCommission:
                    providerData['type_frais'] == "percentage",
                logoUrl: providerData['logo'] ?? "",
                phoneNumberPrefixes:
                    (providerData['prefix_tel'] as List?)?.cast<String>() ?? [],
              ),
            );
          }
        }

        providers.sort((a, b) {
          if (a.isAvailable == b.isAvailable) return 0;
          return a.isAvailable ? -1 : 1; // Les disponibles (true) en haut
        });
        return providers;
      },
    );
  }

  @override
  Future<double> getClientBalance(String walletId) {
    return sendRequest(
      method: ApiMethod.get,
      url: "$_baserUrl/api/soldeWallet/$walletId",
      responseHandler: (response) {
        final jsonData = json.decode(utf8.decode(response));
        return jsonData['solde']?.toDouble() ?? 0.0;
      },
    );
  }

  @override
  Future<WalletModel> getClientWalletInfos(String token) {
    return sendRequest(
      method: ApiMethod.get,
      url: "$_baserUrl/api/user/me",
      token: token,
      responseHandler: (response) {
        DynamicMap jsonData = json.decode(utf8.decode(response));
        return WalletModel.fromRemoteJson(json: jsonData, token: token);
      },
    );
  }
}
