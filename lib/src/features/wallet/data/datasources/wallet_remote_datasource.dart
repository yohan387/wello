import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/features/wallet/data/datasources/i_wallet_data_source.dart';

class WalletRemoteDataSource implements IWalletDataSource {
  static const String _baseUrl = 'https://api-main-dev.finapay.net';

  final ApiClient _apiClient;

  WalletRemoteDataSource({required ApiClient apiClient})
    : _apiClient = apiClient;

  @override
  Future<Wallet> getBalance(String walletId) async {
    try {
      final url = '$_baseUrl/api/soldeWallet/$walletId';

      final response = await _apiClient.get(
        url: url,
        headers: {},
        context: 'getWalletBalance',
        authenticated: true,
      );

      final double balance =
          (response.data['solde'] as num?)?.toDouble() ?? 0.0;
      final wallet = Wallet(
        id: walletId,
        telephone: '', // Not provided by this endpoint
        solde: balance,
      );

      return wallet;
    } catch (e, stackTrace) {
      throw ServerException(
        message: 'Erreur lors de la récupération du solde',
        error: e,
        stackTrace: stackTrace,
        context: 'WalletRemoteDataSource.getBalance',
      );
    }
  }
}
