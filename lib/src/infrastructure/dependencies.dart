import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welloo_sdk/src/providers/wello_provider_service.dart';
import 'package:welloo_sdk/src/services/provider_registry.dart';
import 'package:welloo_sdk/src/infrastructure/backend_service.dart';
import 'package:welloo_sdk/src/infrastructure/local_storage_service.dart';
import 'package:welloo_sdk/src/providers/mtn_provider_service.dart';
import 'package:welloo_sdk/src/providers/wave_provider_service.dart';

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
      // Backend service
      ..registerSingleton<BackendService>(
        BackendService(httpClient: httpClient),
      )
      // Provider registry with all available implementations
      ..registerSingleton<ProviderRegistry>(
        ProviderRegistry(
          backendService: sl<BackendService>(),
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
