import 'package:get_it/get_it.dart';
import 'package:welloo_sdk/src/features/wallet/data/wallet_remote_datasource.dart';
import 'package:welloo_sdk/src/features/wallet/data/mock_wallet_remote_datasource.dart';
import 'package:welloo_sdk/src/features/wallet/data/i_wallet_data_source.dart';
import 'package:welloo_sdk/src/features/wallet/domain/wallet_repository.dart';
import 'package:welloo_sdk/src/shared/data/i_auth_token_service.dart';
import 'package:welloo_sdk/src/shared/data/i_client_local_storage_service.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';
import 'package:welloo_sdk/src/shared/config/sdk_config.dart';

class WalletInjection {
  static void init(GetIt sl) {
    sl.registerSingleton<IWalletDataSource>(
      SdkConfig.mockMode
          ? MockWalletRemoteDataSource()
          : WalletRemoteDataSource(
              apiClient: sl<ApiClient>(),
              tokenService: sl<IAuthTokenService>(),
            ),
    );

    sl.registerSingleton<WalletRepository>(
      WalletRepository(
        dataSource: sl<IWalletDataSource>(),
        clientStorage: sl<IClientLocalStorageService>(),
        networkInfo: sl(),
      ),
    );
  }
}
