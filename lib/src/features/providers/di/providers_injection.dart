import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/features/authentication/data/auth_local_storage_service.dart';
import 'package:welloo_sdk/src/features/providers/datasources/providers_remote_data_source.dart';
import 'package:welloo_sdk/src/features/providers/services/mtn_provider_service.dart';
import 'package:welloo_sdk/src/features/providers/services/wave_provider_service.dart';
import 'package:welloo_sdk/src/features/providers/services/wello_provider_service.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';

/// Providers feature dependency injection
class ProvidersInjection {
  static void init(GetIt sl) {
    // Remote data source
    sl.registerSingleton<ProvidersRemoteDataSource>(
      ProvidersRemoteDataSource(httpClient: sl<http.Client>()),
    );

    // Provider services - Inject ApiClient
    // LazySingleton car stateless et utilisés dans un singleton (ProviderRepository)
    sl.registerLazySingleton<WaveProviderService>(
      () => WaveProviderService(
        apiClient: sl<ApiClient>(),
      ),
    );

    sl.registerLazySingleton<MtnProviderService>(
      () => MtnProviderService(
        httpClient: sl<http.Client>(),
      ),
    );

    sl.registerLazySingleton<WelloProviderService>(
      () => WelloProviderService(
        apiClient: sl<ApiClient>(),
      ),
    );

    // Provider repository with all available services implementations
    sl.registerSingleton<ProviderRepository>(
      ProviderRepository(
        providersRemoteDataSource: sl<ProvidersRemoteDataSource>(),
        authStorage: sl<AuthLocalStorageService>(),
        availableImplementations: [
          sl<WaveProviderService>(),
          sl<MtnProviderService>(),
          sl<WelloProviderService>(),
          // Add more providers here as needed
        ],
      ),
    );
  }
}
