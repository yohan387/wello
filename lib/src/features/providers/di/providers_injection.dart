import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/features/providers/datasources/providers_remote_data_source.dart';
import 'package:welloo_sdk/src/features/providers/services/mtn_provider_service.dart';
import 'package:welloo_sdk/src/features/providers/services/wave_provider_service.dart';
import 'package:welloo_sdk/src/features/providers/services/wello_provider_service.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';

/// Providers feature dependency injection
class ProvidersInjection {
  static void init(GetIt sl) {
    // Remote data source
    sl.registerSingleton<ProvidersRemoteDataSource>(
      ProvidersRemoteDataSource(httpClient: sl<http.Client>()),
    );

    // Provider repository with all available services implementations
    sl.registerSingleton<ProviderRepository>(
      ProviderRepository(
        providersRemoteDataSource: sl<ProvidersRemoteDataSource>(),
        availableImplementations: [
          WaveProviderService(httpClient: sl<http.Client>()),
          MtnProviderService(httpClient: sl<http.Client>()),
          WelloProviderService(httpClient: sl<http.Client>()),
          // Add more providers here as needed
        ],
      ),
    );
  }
}
