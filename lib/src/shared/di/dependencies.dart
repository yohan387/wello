import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welloo_sdk/src/features/authentication/di/authentication_injection.dart';
import 'package:welloo_sdk/src/features/contacts/di/contacts_injection.dart';
import 'package:welloo_sdk/src/features/providers/di/providers_injection.dart';
import 'package:welloo_sdk/src/features/transactions/di/transactions_injection.dart';
import 'package:welloo_sdk/src/features/wallet/di/wallet_injection.dart';
import 'package:welloo_sdk/src/shared/services/connectivity_service.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';
import 'package:welloo_sdk/src/shared/network/mock_api_client.dart';
import 'package:welloo_sdk/src/shared/network/mock_api_client_adapter.dart';
import 'package:welloo_sdk/src/shared/config/sdk_config.dart';

/// Global service locator instance
final sl = GetIt.instance;

/// Main Dependency Injection container
/// Coordinates feature-specific dependency injection modules
class Dependencies {
  /// Initialize all application dependencies
  ///
  /// This method:
  /// 1. Registers core infrastructure dependencies (HTTP client, storage, connectivity)
  /// 2. Delegates feature-specific dependencies to their respective injection modules
  ///
  /// [mockMode] If true, all API calls and data sources are mocked
  static Future<void> init({bool mockMode = false}) async {
    SdkConfig.mockMode = mockMode;

    // Initialize core infrastructure dependencies
    await _initCore();

    // Initialize feature-specific dependencies
    _initFeatures();
  }

  /// Initialize core infrastructure dependencies
  static Future<void> _initCore() async {
    // External packages - these are used across multiple features
    final prefs = await SharedPreferences.getInstance();
    final httpClient = http.Client();
    final connectivity = Connectivity();

    // Register external dependencies
    sl
      ..registerSingleton<http.Client>(httpClient)
      ..registerSingleton<SharedPreferences>(prefs)
      ..registerSingleton<Connectivity>(connectivity);

    // Register shared services
    sl.registerLazySingleton<IConnectivityService>(
      () => ConnectivityService(connectivity: sl<Connectivity>()),
    );

    // Register API Client (mock or real based on SdkConfig.mockMode)
    if (SdkConfig.mockMode) {
      sl.registerLazySingleton<ApiClient>(
        () => MockApiClientAdapter(
          mockClient: MockApiClient(
            failureRate: 0.2,
            minDelaySeconds: 1,
            maxDelaySeconds: 3,
          ),
          httpClient: sl<http.Client>(),
          connectivityService: sl<IConnectivityService>(),
        ),
      );
    } else {
      sl.registerLazySingleton<ApiClient>(
        () => ApiClient(
          httpClient: sl<http.Client>(),
          connectivityService: sl<IConnectivityService>(),
        ),
      );
    }
  }

  /// Initialize all feature-specific dependencies
  static void _initFeatures() {
    // Each feature manages its own dependencies
    AuthenticationInjection.init(sl);
    WalletInjection.init(sl);
    ContactsInjection.init(sl);
    ProvidersInjection.init(sl);
    TransactionsInjection.init(sl);
  }

  /// Dispose resources and reset service locator
  static Future<void> dispose() async {
    // Clean up HTTP client
    final httpClient = sl<http.Client>();
    httpClient.close();

    // Reset all registrations
    await sl.reset();

    // Reset SDK configuration
    SdkConfig.reset();
  }
}
