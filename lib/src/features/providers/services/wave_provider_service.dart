import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/providers/services/_provider_service_interface.dart';
import 'package:welloo_sdk/src/shared/errors/error.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';
import 'package:welloo_sdk/src/shared/network/api_response.dart';

/// Wave provider service implementation
class WaveProviderService extends BaseProviderService {
  static const String _baseUrl =
      'https://api-transaction-dev.finapay.net/api/service-transaction/v2';

  final ApiClient _apiClient;

  WaveProviderService({
    required http.Client httpClient,
    super.idempotencyService,
  })  : _apiClient = ApiClient(httpClient: httpClient),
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
    log('WaveProviderService: Processing deposit for ${request.amount}');

    final response = await _apiClient.post(
      url: '$_baseUrl/deposit',
      headers: {
        'idempotency-key': getIdempotencyKey(request),
      },
      body: {
        'wallet': request.senderPhoneNumber,
        'operator': 'wave-ci',
        'restrict_payer_mobile': '+225${request.receiverPhoneNumber}',
        'montant_a_debiter_operateur': request.amount,
        'error_url': '',
        'success_url': '',
      },
      context: 'Wave deposit',
    );

    return _parseDepositResponse(response);
  }

  @override
  Future<TransactionResult> processTransfer(TransferRequest request) async {
    log('WaveProviderService: Processing transfer for ${request.amount}');

    final response = await _apiClient.post(
      url: '$_baseUrl/transfer',
      headers: {
        'idempotency-key': getIdempotencyKey(request),
      },
      body: {
        "operator": "wave-ci",
        "restrict_payer_mobile": "+225${request.recipientPhoneNumber}",
        "montant_a_crediter_operateur": request.amount,
        "wallet": request.senderPhoneNumber,
      },
      context: 'Wave transfer',
    );

    return _parseTransferResponse(response);
  }

  /// Parse la réponse de dépôt
  DepositResult _parseDepositResponse(ApiResponse response) {
    final transactionId = response.get<String>('reference');
    final launchUrl = response.data['payload']?['launch_url'] as String?;

    if (transactionId == null || launchUrl == null) {
      throw ApiException(
        message: 'Réponse invalide',
        description:
            'La réponse de l\'API Wave ne contient pas les données requises (reference ou launch_url)',
        statusCode: 500,
      );
    }

    log('WaveProviderService: Deposit successful, transaction: $transactionId');

    return WaveDepositResult(
      transactionId: transactionId,
      status: TransactionStatus.inProgress,
      launchUrl: launchUrl,
      timestamp: DateTime.now(),
    );
  }

  /// Parse la réponse de transfert
  TransactionResult _parseTransferResponse(ApiResponse response) {
    final transactionId = response.get<String>("reference");

    if (transactionId == null) {
      throw ApiException(
        message: "Impossible d'initier le transfert",
        description: "Erreur de l'API Wave : Pas de référence de transaction",
        statusCode: 500,
      );
    }

    log('WaveProviderService: Transfer successful, transaction: $transactionId');

    return TransactionResult(
      status: TransactionStatus.pending,
      transactionId: transactionId,
      timestamp: DateTime.now(),
    );
  }
}
