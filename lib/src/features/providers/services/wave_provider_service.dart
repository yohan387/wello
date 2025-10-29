import 'dart:convert';
import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/providers/services/_provider_service_interface.dart';

/// Wave provider service implementation
class WaveProviderService extends BaseProviderService {
  static const String _baseUrl =
      'https://api-transaction-dev.finapay.net/api/service-transaction/v2';

  final http.Client _httpClient;

  WaveProviderService({required http.Client httpClient})
    : _httpClient = httpClient,
      super(
        ProviderMetadata(
          code: 'OP004',
          displayName: 'Wave',
          logoUrl: '',
          capabilities: {TransactionType.deposit, TransactionType.transfer},
          fees: 0.0,
          commission: 0.0,
          usePercentageForCommission: false,
          isAvailable: true,
        ),
      );

  @override
  Future<DepositResult> processDeposit(DepositRequest request) async {
    try {
      log('WaveProviderService: Processing deposit for ${request.amount}');

      final response = await _httpClient
          .post(
            Uri.parse('$_baseUrl/deposit'),
            headers: {
              'Content-Type': 'application/json',
              'idempotency-key': _generateIdempotencyKey(),
            },
            body: json.encode({
              'wallet': request.senderPhoneNumber,
              'operator': 'wave-ci',
              'restrict_payer_mobile': '+225${request.receiverPhoneNumber}',
              'montant_a_debiter_operateur': request.amount,
              'error_url': '',
              'success_url': '',
            }),
          )
          .timeout(const Duration(minutes: 2));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(utf8.decode(response.bodyBytes));

        final transactionId = jsonResponse['reference'] as String?;
        final launchUrl = jsonResponse['payload']?['launch_url'] as String?;

        if (transactionId == null || launchUrl == null) {
          throw Exception('Invalid response from Wave API');
        }

        log(
          'WaveProviderService: Deposit successful, transaction: $transactionId',
        );

        return WaveDepositResult(
          transactionId: transactionId,
          status: TransactionStatus.inProgress,
          launchUrl: launchUrl,
          timestamp: DateTime.now(),
        );
      } else {
        throw Exception('Wave API error: ${response.statusCode}');
      }
    } catch (e) {
      log('WaveProviderService: Deposit failed: $e');
      rethrow;
    }
  }

  String _generateIdempotencyKey() {
    return 'wave_${DateTime.now().millisecondsSinceEpoch}';
  }
}
