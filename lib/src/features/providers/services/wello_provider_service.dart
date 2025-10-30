import 'dart:developer';

import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/providers/services/_provider_service_interface.dart';
import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/shared/errors/error.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';
import 'package:welloo_sdk/src/shared/network/api_response.dart';

/// Wello provider service implementation

class WelloProviderService extends BaseProviderService {
  static const String _baseUrl =
      'https://api-transaction-dev.finapay.net/api/service-transaction/v2';

  final ApiClient _apiClient;

  WelloProviderService({
    required http.Client httpClient,
    super.idempotencyService,
  })  : _apiClient = ApiClient(httpClient: httpClient),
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
    log('WelloProviderService: Processing transfer for ${request.amount}');

    final response = await _apiClient.post(
      url: '$_baseUrl/transfer',
      headers: {
        'idempotency-key': getIdempotencyKey(request),
      },
      body: {
        "montant_a_debiter": request.amount,
        "operator": "finapay-ci",
        "wallet_cible": request.recipientPhoneNumber,
        "wallet_source": request.senderPhoneNumber,
      },
      context: 'Wello transfer',
    );

    return _parseTransferResponse(response);
  }

  /// Parse la réponse de transfert
  TransactionResult _parseTransferResponse(ApiResponse response) {
    final transactionReference = response.get<String>("reference");

    if (transactionReference == null) {
      throw ApiException(
        message: "Impossible d'initier le transfert",
        description: "Erreur de l'API Wello : Pas de référence de transaction",
        statusCode: 500,
      );
    }

    log('WelloProviderService: Transfer successful, transaction: $transactionReference');

    return TransactionResult(
      status: TransactionStatus.pending,
      transactionId: transactionReference,
      timestamp: DateTime.now(),
    );
  }
}
