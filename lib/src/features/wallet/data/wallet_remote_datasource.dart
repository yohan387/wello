import 'dart:developer';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/features/wallet/data/i_wallet_data_source.dart';
import 'package:welloo_sdk/src/shared/data/i_auth_token_service.dart';

class WalletRemoteDataSource implements IWalletDataSource {
  static const String _baseUrl = 'https://api-main-dev.finapay.net';

  final ApiClient _apiClient;
  final IAuthTokenService _tokenService;

  WalletRemoteDataSource({
    required ApiClient apiClient,
    required IAuthTokenService tokenService,
  }) : _apiClient = apiClient,
       _tokenService = tokenService;

  @override
  Future<Wallet> getBalance(String walletId) async {
    try {
      log('WalletRemoteDataSource: Fetching balance for wallet $walletId');

      final accessToken = await _tokenService.getValidAccessToken();

      final url = '$_baseUrl/api/wallet/balance';
      final response = await _apiClient.get(
        url: url,
        headers: {'Authorization': 'Bearer $accessToken'},
        context: 'getWalletBalance',
      );

      final wallet = Wallet.fromJson(response.data);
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
