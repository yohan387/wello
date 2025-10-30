import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welloo_sdk/src/features/authentication/data/authentication_remote_data_source.dart';
import 'package:welloo_sdk/src/features/authentication/data/auth_local_storage_service.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';

/// Authentication feature dependency injection
class AuthenticationInjection {
  static void init(GetIt sl) {
    // Local storage service
    sl.registerSingleton<AuthLocalStorageService>(
      AuthLocalStorageService(sl<SharedPreferences>()),
    );

    // Remote data sources
    sl.registerSingleton<AuthenticationRemoteDataSource>(
      AuthenticationRemoteDataSource(apiClient: sl<ApiClient>()),
    );
  }
}
