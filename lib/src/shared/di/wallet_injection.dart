import 'package:get_it/get_it.dart';
import 'package:welloo_sdk/src/features/wallet/data/wallet_remote_datasource.dart';
import 'package:welloo_sdk/src/features/wallet/data/mock_wallet_remote_datasource.dart';
import 'package:welloo_sdk/src/features/wallet/data/i_wallet_data_source.dart';
import 'package:welloo_sdk/src/features/wallet/domain/repositories/wallet_repository.dart' as domain;
import 'package:welloo_sdk/src/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:welloo_sdk/src/features/wallet/domain/usecases/get_wallet_balance_usecase.dart';
import 'package:welloo_sdk/src/features/wallet/domain/usecases/refresh_wallet_usecase.dart';
import 'package:welloo_sdk/src/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:welloo_sdk/src/shared/data/i_client_local_storage_service.dart';
import 'package:welloo_sdk/src/shared/network/authenticated_api_client.dart';
import 'package:welloo_sdk/src/shared/config/sdk_config.dart';

class WalletInjection {
  static void init(GetIt sl) {
    sl.registerFactory(
      () => WalletCubit(
        getBalance: sl<GetWalletBalanceUseCase>(),
        refreshWallet: sl<RefreshWalletUseCase>(),
      ),
    );

    sl.registerLazySingleton(
      () => GetWalletBalanceUseCase(sl<domain.WalletRepository>()),
    );

    sl.registerLazySingleton(
      () => RefreshWalletUseCase(sl<domain.WalletRepository>()),
    );

    sl.registerLazySingleton<domain.WalletRepository>(
      () => WalletRepositoryImpl(
        dataSource: sl<IWalletDataSource>(),
        clientStorage: sl<IClientLocalStorageService>(),
        networkInfo: sl(),
      ),
    );

    sl.registerSingleton<IWalletDataSource>(
      SdkConfig.mockMode
          ? MockWalletRemoteDataSource()
          : WalletRemoteDataSource(
              apiClient: sl<AuthenticatedApiClient>(),
            ),
    );
  }
}
