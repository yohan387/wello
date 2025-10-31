import 'dart:developer';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';

/// Remote data source for wallet operations
///
/// Handles API calls for wallet balance and transactions
class WalletRemoteDataSource {
  static const String _baseUrl = 'https://api-main-dev.finapay.net';

  final ApiClient _apiClient;

  WalletRemoteDataSource({required ApiClient apiClient})
      : _apiClient = apiClient;

  /// Get wallet balance from API
  ///
  /// Fetches the current balance for the specified wallet
  Future<Wallet> getBalance(String accessToken, String walletId) async {
    try {
      log('WalletRemoteDataSource: Fetching balance for wallet $walletId');

      // Make API call to get wallet balance
      final url = '$_baseUrl/api/wallet/balance';
      final response = await _apiClient.get(
        url: url,
        headers: {'Authorization': 'Bearer $accessToken'},
        context: 'getWalletBalance',
      );

      // Parse and return Wallet
      final wallet = Wallet.fromJson(response.data);
      log('WalletRemoteDataSource: Balance retrieved: ${wallet.solde} FCFA');

      return wallet;
    } catch (e) {
      log('WalletRemoteDataSource: Error fetching balance: $e');
      rethrow;
    }
  }
}
