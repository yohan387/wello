import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/shared/data/i_auth_token_service.dart';
import 'package:welloo_sdk/src/features/providers/datasources/i_providers_data_source.dart';
import 'package:welloo_sdk/src/features/providers/datasources/providers_remote_data_source.dart';
import 'package:welloo_sdk/src/features/providers/datasources/mock_providers_remote_data_source.dart';
import 'package:welloo_sdk/src/features/providers/services/wave_provider_service.dart';
import 'package:welloo_sdk/src/features/providers/services/wello_provider_service.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';
import 'package:welloo_sdk/src/shared/config/sdk_config.dart';

class ProvidersInjection {
  static void init(GetIt sl) {
    sl.registerSingleton<IProvidersDataSource>(
      SdkConfig.mockMode
          ? MockProvidersRemoteDataSource()
          : ProvidersRemoteDataSource(httpClient: sl<http.Client>()),
    );

    sl.registerLazySingleton<WaveProviderService>(
      () => WaveProviderService(
        apiClient: sl<ApiClient>(),
        tokenService: sl<IAuthTokenService>(),
      ),
    );

    sl.registerLazySingleton<WelloProviderService>(
      () => WelloProviderService(
        apiClient: sl<ApiClient>(),
        tokenService: sl<IAuthTokenService>(),
      ),
    );

    sl.registerSingleton<ProviderRepository>(
      ProviderRepository(
        dataSource: sl<IProvidersDataSource>(),
        tokenService: sl<IAuthTokenService>(),
        availableImplementations: [
          sl<WaveProviderService>(),
          sl<WelloProviderService>(),
        ],
      ),
    );
  }
}
