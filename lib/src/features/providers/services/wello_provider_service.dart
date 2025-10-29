import 'dart:convert';
import 'dart:developer';

import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/providers/services/_provider_service_interface.dart';
import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/shared/errors/error.dart';

/// Wello provider service implementation

class WelloProviderService extends BaseProviderService {
  static const String _baseUrl =
      'https://api-transaction-dev.finapay.net/api/service-transaction/v2';

  final http.Client _httpClient;

  WelloProviderService({required http.Client httpClient})
    : _httpClient = httpClient,
      super(
        ProviderMetadata(
          code: 'OP005',
          displayName: 'Wello',
          logoUrl: '',
          capabilities: {TransactionType.transfer},
          fees: 0.0,
          commission: 0.0,
          usePercentageForCommission: false,
          isAvailable: true,
        ),
      );

  @override
  Future<TransactionResult> processTransfer(TransferRequest request) async {
    try {
      log('WelloProviderService: Processing transfer for ${request.amount}');

      final response = await _httpClient
          .post(
            Uri.parse('$_baseUrl/transfer'),
            headers: {
              'Content-Type': 'application/json',
              'idempotency-key': _generateIdempotencyKey(),
            },
            body: json.encode({
              "montant_a_debiter": request.amount,
              "operator": "finapay-ci",
              "wallet_cible": request.recipientPhoneNumber,
              "wallet_source": request.senderPhoneNumber,
            }),
          )
          .timeout(const Duration(minutes: 2));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(utf8.decode(response.bodyBytes));

        final String? transactionReference =
            jsonResponse["reference"] as String?;

        if (transactionReference == null) {
          throw ApiException(
            message: "Impossible d'initier le transfert",
            description:
                "Erreur de l'API Wello : Pas de référence de transaction ou statut",
            statusCode: 500,
          );
        }

        return TransactionResult(
          status: TransactionStatus.pending,
          transactionId: transactionReference,
          timestamp: DateTime.now(),
        );
      }
      throw ApiException(
        message: "Erreur lors du traitement du transfert",
        description:
            "Erreur de l'API Wello : ${response.statusCode} ${response.reasonPhrase}",
        statusCode: response.statusCode,
      );
    } catch (e) {
      log('WelloProviderService: Error processing transfer: $e');
      throw ApiException(
        message: "Erreur lors du traitement du transfert",
        description: e.toString(),
        statusCode: 500,
      );
    }
  }

  String _generateIdempotencyKey() {
    return 'wello_${DateTime.now().millisecondsSinceEpoch}';
  }
}
