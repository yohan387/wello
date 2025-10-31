import 'package:get_it/get_it.dart';
import 'package:welloo_sdk/src/features/wallet/data/wallet_remote_datasource.dart';
import 'package:welloo_sdk/src/features/wallet/data/mock_wallet_remote_datasource.dart';
import 'package:welloo_sdk/src/features/wallet/domain/wallet_repository.dart';
import 'package:welloo_sdk/src/features/authentication/data/auth_token_service.dart';
import 'package:welloo_sdk/src/features/authentication/data/client_local_storage_service.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';

/// Wallet feature dependency injection
class WalletInjection {
  static void init(GetIt sl) {
    // Always register both data sources (repository will choose based on mode)
    sl.registerSingleton<WalletRemoteDataSource>(
      WalletRemoteDataSource(apiClient: sl<ApiClient>()),
    );

    sl.registerSingleton<MockWalletRemoteDataSource>(
      MockWalletRemoteDataSource(),
    );

    // Wallet repository
    sl.registerSingleton<WalletRepository>(
      WalletRepository(
        remoteDataSource: sl<WalletRemoteDataSource>(),
        mockDataSource: sl<MockWalletRemoteDataSource>(),
        clientStorage: sl<ClientLocalStorageService>(),
        tokenService: sl<AuthTokenService>(),
      ),
    );
  }
}
