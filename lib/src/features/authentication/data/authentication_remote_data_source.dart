import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/shared/entities/client.dart';

/// Remote data source for authentication-related API calls
class AuthenticationRemoteDataSource {
  final http.Client _httpClient;

  AuthenticationRemoteDataSource({required http.Client httpClient})
    : _httpClient = httpClient;

  /// Get user information (client + wallet) - FAKE IMPLEMENTATION
  /// Returns mock data matching the JSON format provided
  Future<Client> getUserInfo(String accessToken) async {
    try {
      log('AuthenticationRemoteDataSource: Fetching user info (FAKE)');

      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 500));

      // Mock JSON response (based on user's provided format)
      final mockResponse = {
        "sub": "16cb630c-2cc6-41c0-8dd3-490a0d1d8165",
        "preferred_username": "0564256864",
        "wallet": {
          "id": "688baf8616d9155e7c812317",
          "telephone": "0564256864",
          "balance": 295.0,
          "client": {
            "nom": "Tam",
            "prenoms": "Bonheur",
            "kyc_status": "validé",
          },
        },
      };

      // Parse and return Client
      final client = Client.fromJson(mockResponse);
      log(
        'AuthenticationRemoteDataSource: User info retrieved (${client.fullName})',
      );

      return client;
    } catch (e) {
      log('AuthenticationRemoteDataSource: Error fetching user info: $e');
      rethrow;
    }
  }

  /// Refresh access token using refresh token - FAKE IMPLEMENTATION
  Future<String> refreshAccessToken(String refreshToken) async {
    try {
      log('AuthenticationRemoteDataSource: Refreshing access token (FAKE)');

      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 300));

      // Return a new fake token
      final newToken =
          'eyJhbGci_REFRESHED_${DateTime.now().millisecondsSinceEpoch}';

      log('AuthenticationRemoteDataSource: Access token refreshed');
      return newToken;
    } catch (e) {
      log('AuthenticationRemoteDataSource: Error refreshing token: $e');
      rethrow;
    }
  }
}
