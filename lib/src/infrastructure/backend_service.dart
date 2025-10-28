import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/models/provider_metadata.dart';
import 'package:welloo_sdk/src/models/transaction_type.dart';
import 'package:welloo_sdk/src/shared/entities/client.dart';

/// Service for communicating with Welloo backend API
class BackendService {
  static const String _baseUrl = 'https://api-main-dev.finapay.net';

  // Fake endpoints for user registration (will be replaced with real ones)
  static const String _fakeUserInfoUrl =
      'https://api-fake.finapay.net/api/user/info';
  static const String _fakeRefreshUrl =
      'https://api-fake.finapay.net/api/auth/refresh';

  final http.Client _httpClient;

  BackendService({required http.Client httpClient}) : _httpClient = httpClient;

  /// Get providers metadata for a specific transaction type
  Future<List<ProviderMetadata>> getProvidersMetaData({
    required String token,
    required TransactionType transactionType,
  }) async {
    try {
      log('BackendService: Fetching providers for ${transactionType.label}');

      final url = Uri.parse(
        '$_baseUrl/api/operateurs/groupe?type_transaction=${transactionType.apiParam}',
      );

      final response = await _httpClient
          .get(
            url,
            headers: {
              'Content-Type': 'application/json',
              if (token.isNotEmpty) 'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(
          utf8.decode(response.bodyBytes),
        );

        final List<ProviderMetadata> providers = [];

        // Parse grouped providers
        for (var key in jsonData.keys) {
          final List<dynamic> providersList = jsonData[key] as List<dynamic>;

          for (var providerData in providersList) {
            try {
              final metadata = ProviderMetadata(
                code: providerData['code'] as String,
                displayName: providerData['libelle'] as String,
                logoUrl: providerData['logo'] as String? ?? '',
                capabilities: {transactionType}, // Add current type
                fees: (providerData['frais'] as num?)?.toDouble() ?? 0.0,
                commission:
                    (providerData['commission'] as num?)?.toDouble() ?? 0.0,
                usePercentageForCommission:
                    (providerData['type_frais'] as String?) == 'percentage',
                isAvailable: providerData['is_available'] as bool? ?? false,
                phoneNumberPrefixes:
                    (providerData['prefix_tel'] as List?)?.cast<String>() ?? [],
              );

              providers.add(metadata);
            } catch (e) {
              log('BackendService: Error parsing provider: $e');
            }
          }
        }

        // Sort by availability
        providers.sort((a, b) {
          if (a.isAvailable == b.isAvailable) return 0;
          return a.isAvailable ? -1 : 1;
        });

        log('BackendService: Found ${providers.length} providers');
        return providers;
      } else {
        throw Exception('Failed to load providers: ${response.statusCode}');
      }
    } catch (e) {
      log('BackendService: Error fetching providers: $e');
      rethrow;
    }
  }

  /// Get user information (client + wallet) - FAKE IMPLEMENTATION
  /// Returns mock data matching the JSON format provided
  Future<Client> getUserInfo(String accessToken) async {
    try {
      log('BackendService: Fetching user info (FAKE)');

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
      log('BackendService: User info retrieved (${client.fullName})');

      return client;
    } catch (e) {
      log('BackendService: Error fetching user info: $e');
      rethrow;
    }
  }

  /// Refresh access token using refresh token - FAKE IMPLEMENTATION
  Future<String> refreshAccessToken(String refreshToken) async {
    try {
      log('BackendService: Refreshing access token (FAKE)');

      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 300));

      // Return a new fake token
      final newToken =
          'eyJhbGci_REFRESHED_${DateTime.now().millisecondsSinceEpoch}';

      log('BackendService: Access token refreshed');
      return newToken;
    } catch (e) {
      log('BackendService: Error refreshing token: $e');
      rethrow;
    }
  }
}
