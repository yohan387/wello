import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welloo_sdk/src/features/authentication/data/auth_token_service.dart';
import 'package:welloo_sdk/src/features/authentication/di/authentication_injection.dart';
import 'package:welloo_sdk/src/features/contacts/di/contacts_injection.dart';
import 'package:welloo_sdk/src/features/providers/di/providers_injection.dart';
import 'package:welloo_sdk/src/features/transactions/di/transactions_injection.dart';
import 'package:welloo_sdk/src/features/wallet/di/wallet_injection.dart';
import 'package:welloo_sdk/src/shared/config/sdk_config.dart';
import 'package:welloo_sdk/src/shared/data/i_auth_token_service.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';
import 'package:welloo_sdk/src/shared/network/authenticated_api_client.dart';
import 'package:welloo_sdk/src/shared/network/mock_api_client.dart';
import 'package:welloo_sdk/src/shared/network/mock_api_client_adapter.dart';
import 'package:welloo_sdk/src/shared/network/network_info.dart';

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

    // Register external dependencies
    sl
      ..registerSingleton<http.Client>(httpClient)
      ..registerSingleton<SharedPreferences>(prefs);

    // Network Info
    sl.registerLazySingleton<INetworkInfo>(
      () => NetworkInfo(Connectivity()),
    );

    // Auth Token Service (needs http.Client for refresh token API call)
    sl.registerLazySingleton<IAuthTokenService>(
      () => AuthTokenService(
        prefs: sl<SharedPreferences>(),
        httpClient: sl<http.Client>(),
      ),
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
        ),
      );
    } else {
      sl.registerLazySingleton<ApiClient>(
        () => ApiClient(httpClient: sl<http.Client>()),
      );
    }

    // AuthenticatedApiClient (with automatic token refresh)
    sl.registerLazySingleton<AuthenticatedApiClient>(
      () => AuthenticatedApiClient(
        apiClient: sl<ApiClient>(),
        tokenService: sl<IAuthTokenService>(),
      ),
    );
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
