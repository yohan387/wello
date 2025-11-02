import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/providers/datasources/i_providers_data_source.dart';

class ProvidersRemoteDataSource implements IProvidersDataSource {
  static const String _baseUrl = 'https://api-main-dev.finapay.net';

  final http.Client _httpClient;

  ProvidersRemoteDataSource({required http.Client httpClient})
    : _httpClient = httpClient;

  @override
  Future<List<ProviderMetadata>> getProvidersMetaData({
    required String token,
    required TransactionType transactionType,
  }) async {
    try {
      log(
        'ProvidersRemoteDataSource: Fetching providers for ${transactionType.label}',
      );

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
                    (providerData['type_frais'] as String?) == 'pourcentage',
                isAvailable: providerData['is_available'] as bool? ?? false,
                phoneNumberPrefixes:
                    (providerData['prefix_tel'] as List?)?.cast<String>() ?? [],
              );

              providers.add(metadata);
            } catch (e) {
              log('ProvidersRemoteDataSource: Error parsing provider: $e');
            }
          }
        }

        // Sort by availability
        providers.sort((a, b) {
          if (a.isAvailable == b.isAvailable) return 0;
          return a.isAvailable ? -1 : 1;
        });

        log('ProvidersRemoteDataSource: Found ${providers.length} providers');
        return providers;
      } else {
        throw Exception('Failed to load providers: ${response.statusCode}');
      }
    } catch (e) {
      log('ProvidersRemoteDataSource: Error fetching providers: $e');
      rethrow;
    }
  }
}
