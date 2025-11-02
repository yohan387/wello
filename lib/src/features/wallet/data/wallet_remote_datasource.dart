import 'dart:developer';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/network/authenticated_api_client.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/features/wallet/data/i_wallet_data_source.dart';

class WalletRemoteDataSource implements IWalletDataSource {
  static const String _baseUrl = 'https://api-main-dev.finapay.net';

  final AuthenticatedApiClient _apiClient;

  WalletRemoteDataSource({
    required AuthenticatedApiClient apiClient,
  }) : _apiClient = apiClient;

  @override
  Future<Wallet> getBalance(String walletId) async {
    try {
      log('WalletRemoteDataSource: Fetching balance for wallet $walletId');

      final url = '$_baseUrl/api/soldeWallet/$walletId';

      // AuthenticatedApiClient gère automatiquement le token et le refresh
      final response = await _apiClient.get(
        url: url,
        context: 'getWalletBalance',
      );

      // API returns just { "solde": number }, create minimal Wallet
      final double balance = (response.data['solde'] as num?)?.toDouble() ?? 0.0;
      final wallet = Wallet(
        id: walletId,
        telephone: '', // Not provided by this endpoint
        solde: balance,
      );
      log('WalletRemoteDataSource: Balance retrieved: ${wallet.solde} FCFA');

      return wallet;
    } catch (e, stackTrace) {
      log('WalletRemoteDataSource: Error fetching balance: $e');
      throw ServerException(
        message: 'Erreur lors de la récupération du solde',
        error: e,
        stackTrace: stackTrace,
        context: 'WalletRemoteDataSource.getBalance',
      );
    }
  }
}
