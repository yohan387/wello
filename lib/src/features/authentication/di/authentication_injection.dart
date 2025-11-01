import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welloo_sdk/src/core/network/i_network_info.dart';
import 'package:welloo_sdk/src/core/network/network_info.dart';
import 'package:welloo_sdk/src/features/authentication/data/authentication_remote_data_source.dart';
import 'package:welloo_sdk/src/features/authentication/data/auth_token_service.dart';
import 'package:welloo_sdk/src/features/authentication/data/client_local_storage_service.dart';
import 'package:welloo_sdk/src/features/authentication/data/i_auth_token_service.dart';
import 'package:welloo_sdk/src/features/authentication/data/i_authentication_data_source.dart';
import 'package:welloo_sdk/src/features/authentication/data/i_client_local_storage_service.dart';
import 'package:welloo_sdk/src/features/authentication/data/mock_authentication_remote_data_source.dart';
import 'package:welloo_sdk/src/features/authentication/domain/auth_repository.dart';
import 'package:welloo_sdk/src/shared/config/sdk_config.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';

class AuthenticationInjection {
  static void init(GetIt sl) {
    sl.registerLazySingleton<INetworkInfo>(
      () => NetworkInfo(Connectivity()),
    );

    sl.registerSingleton<IAuthTokenService>(
      AuthTokenService(
        prefs: sl<SharedPreferences>(),
      ),
    );

    sl.registerSingleton<IClientLocalStorageService>(
      ClientLocalStorageService(
        prefs: sl<SharedPreferences>(),
      ),
    );

    sl.registerSingleton<IAuthenticationDataSource>(
      SdkConfig.mockMode
          ? AuthenticationMockDataSource()
          : AuthenticationRemoteDataSource(apiClient: sl<ApiClient>()),
    );

    sl.registerSingleton<AuthRepository>(
      AuthRepository(
        clientStorage: sl<IClientLocalStorageService>(),
        remoteDataSource: sl<IAuthenticationDataSource>(),
        tokenService: sl<IAuthTokenService>(),
        networkInfo: sl<INetworkInfo>(),
      ),
    );
  }
}
