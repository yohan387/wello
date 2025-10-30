import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welloo_sdk/src/features/authentication/data/authentication_remote_data_source.dart';
import 'package:welloo_sdk/src/features/authentication/data/auth_token_service.dart';
import 'package:welloo_sdk/src/features/authentication/data/client_local_storage_service.dart';
import 'package:welloo_sdk/src/features/authentication/domain/auth_repository.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';

/// Authentication feature dependency injection
class AuthenticationInjection {
  static void init(GetIt sl) {
    // Token service (handles tokens only)
    sl.registerSingleton<AuthTokenService>(
      AuthTokenService(
        prefs: sl<SharedPreferences>(),
      ),
    );

    // Client storage service (handles client/wallet data)
    sl.registerSingleton<ClientLocalStorageService>(
      ClientLocalStorageService(
        prefs: sl<SharedPreferences>(),
      ),
    );

    // Remote data sources
    sl.registerSingleton<AuthenticationRemoteDataSource>(
      AuthenticationRemoteDataSource(apiClient: sl<ApiClient>()),
    );

    // Auth repository
    sl.registerSingleton<AuthRepository>(
      AuthRepository(
        clientStorage: sl<ClientLocalStorageService>(),
        remoteDataSource: sl<AuthenticationRemoteDataSource>(),
        tokenService: sl<AuthTokenService>(),
      ),
    );
  }
}
