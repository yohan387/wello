import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welloo_sdk/src/features/authentication/data/authentication_remote_data_source.dart';
import 'package:welloo_sdk/src/features/authentication/data/client_local_storage_service.dart';
import 'package:welloo_sdk/src/features/authentication/data/i_authentication_data_source.dart';
import 'package:welloo_sdk/src/shared/data/i_auth_token_service.dart';
import 'package:welloo_sdk/src/shared/data/i_client_local_storage_service.dart';
import 'package:welloo_sdk/src/features/authentication/data/mock_authentication_remote_data_source.dart';
import 'package:welloo_sdk/src/features/authentication/domain/auth_repository.dart';
import 'package:welloo_sdk/src/features/authentication/domain/repositories/auth_repository.dart' as domain;
import 'package:welloo_sdk/src/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:welloo_sdk/src/features/authentication/domain/usecases/register_client_usecase.dart';
import 'package:welloo_sdk/src/features/authentication/domain/usecases/logout_usecase.dart';
import 'package:welloo_sdk/src/features/authentication/domain/usecases/get_current_client_usecase.dart';
import 'package:welloo_sdk/src/features/authentication/domain/usecases/check_user_registered_usecase.dart';
import 'package:welloo_sdk/src/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:welloo_sdk/src/shared/config/sdk_config.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';
import 'package:welloo_sdk/src/shared/network/network_info.dart';

class AuthenticationInjection {
  static void init(GetIt sl) {
    // Note: IAuthTokenService and INetworkInfo are registered in Dependencies._initCore()

    // Cubit (Factory - nouvelle instance à chaque fois)
    sl.registerFactory(
      () => AuthCubit(
        registerClient: sl<RegisterClientUseCase>(),
        logout: sl<LogoutUseCase>(),
        getCurrentClient: sl<GetCurrentClientUseCase>(),
        checkUserRegistered: sl<CheckUserRegisteredUseCase>(),
      ),
    );

    // UseCases
    sl.registerLazySingleton(
      () => RegisterClientUseCase(sl<domain.AuthRepository>()),
    );

    sl.registerLazySingleton(
      () => LogoutUseCase(sl<domain.AuthRepository>()),
    );

    sl.registerLazySingleton(
      () => GetCurrentClientUseCase(sl<domain.AuthRepository>()),
    );

    sl.registerLazySingleton(
      () => CheckUserRegisteredUseCase(sl<domain.AuthRepository>()),
    );

    // Repository (New Clean Architecture)
    sl.registerLazySingleton<domain.AuthRepository>(
      () => AuthRepositoryImpl(
        clientStorage: sl<IClientLocalStorageService>(),
        remoteDataSource: sl<IAuthenticationDataSource>(),
        tokenService: sl<IAuthTokenService>(),
        networkInfo: sl<INetworkInfo>(),
      ),
    );

    // DataSources
    sl.registerSingleton<IClientLocalStorageService>(
      ClientLocalStorageService(prefs: sl<SharedPreferences>()),
    );

    sl.registerSingleton<IAuthenticationDataSource>(
      SdkConfig.mockMode
          ? AuthenticationMockDataSource()
          : AuthenticationRemoteDataSource(apiClient: sl<ApiClient>()),
    );

    // OLD Repository (Keep for backward compatibility during migration)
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
