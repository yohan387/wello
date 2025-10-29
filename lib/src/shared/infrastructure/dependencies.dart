import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welloo_sdk/src/features/authentication/data/authentication_remote_data_source.dart';
import 'package:welloo_sdk/src/features/authentication/data/local_storage_service.dart';
import 'package:welloo_sdk/src/features/providers/datasources/providers_remote_data_source.dart';
import 'package:welloo_sdk/src/features/providers/services/mtn_provider_service.dart';
import 'package:welloo_sdk/src/features/providers/services/wave_provider_service.dart';
import 'package:welloo_sdk/src/features/providers/services/wello_provider_service.dart';
import 'package:welloo_sdk/src/features/providers/repo/provider_repo.dart';

final sl = GetIt.instance;

/// V2 Dependency Injection - Simplified MVC Architecture
class Dependencies {
  static Future<void> init() async {
    // External packages
    final prefs = await SharedPreferences.getInstance();
    final httpClient = http.Client();

    sl
      // Core infrastructure
      ..registerSingleton<http.Client>(httpClient)
      ..registerSingleton<SharedPreferences>(prefs)
      ..registerSingleton(Connectivity())
      // Local storage service
      ..registerSingleton<LocalStorageService>(LocalStorageService(prefs))
      // Remote data sources
      ..registerSingleton<AuthenticationRemoteDataSource>(
        AuthenticationRemoteDataSource(httpClient: httpClient),
      )
      ..registerSingleton<ProvidersRemoteDataSource>(
        ProvidersRemoteDataSource(httpClient: httpClient),
      )
      // Provider registry with all available implementations
      ..registerSingleton<ProviderRepository>(
        ProviderRepository(
          providersRemoteDataSource: sl<ProvidersRemoteDataSource>(),
          availableImplementations: [
            WaveProviderService(httpClient: httpClient),
            MtnProviderService(httpClient: httpClient),
            WelloProviderService(httpClient: httpClient),
            // Add more providers here as needed
          ],
        ),
      );
  }

  /// Dispose resources
  static Future<void> dispose() async {
    final httpClient = sl<http.Client>();
    httpClient.close();
    await sl.reset();
  }
}
