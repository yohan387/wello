import 'dart:developer';

import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';

/// Remote data source for authentication-related API calls
class AuthenticationRemoteDataSource {
  static const String _baseUrl = 'https://api-main-dev.finapay.net';

  final ApiClient _apiClient;

  AuthenticationRemoteDataSource({required ApiClient apiClient})
    : _apiClient = apiClient;

  /// Get user information (client + wallet)
  /// Fetches user data from the authentication API
  Future<Client> getUserInfo(String accessToken) async {
    try {
      log('AuthenticationRemoteDataSource: Fetching user info');

      // Make API call to get user info
      final url = '$_baseUrl/api/user/me';
      final response = await _apiClient.get(
        url: url,
        headers: {'Authorization': 'Bearer $accessToken'},
        context: 'getUserInfo',
      );

      // Parse and return Client
      final client = Client.fromJson(response.data);
      log(
        'AuthenticationRemoteDataSource: User info retrieved (${client.fullName})',
      );

      return client;
    } catch (e) {
      log('AuthenticationRemoteDataSource: Error fetching user info: $e');
      rethrow;
    }
  }
}
