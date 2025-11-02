import 'dart:developer';

import 'package:uuid/uuid.dart';
import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/providers/services/_provider_service_interface.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/shared/network/authenticated_api_client.dart';
import 'package:welloo_sdk/src/shared/network/api_response.dart';

/// Wave provider service implementation
class WaveProviderService extends BaseProviderService {
  static const String _baseUrl =
      'https://api-transaction-dev.finapay.net/api/service-transaction/v2';

  final AuthenticatedApiClient _apiClient;

  WaveProviderService({
    required AuthenticatedApiClient apiClient,
    super.idempotencyService,
  }) : _apiClient = apiClient,
       super(
         ProviderMetadata(
           code: ProvidersCode.wave,
           displayName: 'Wave',
           logoUrl: '',
           capabilities: {TransactionType.deposit, TransactionType.transfer},
           fees: 0.0,
           commission: 0.0,
           usePercentageForCommission: true,
           isAvailable: false,
         ),
       );

  @override
  Future<DepositResult> processDeposit(DepositRequest request) async {
    log('WaveProviderService: Processing deposit for ${request.amount}');

    final idempotencyKey = generateSimpleIdempotencyKey();
    log('WaveProviderService: Using idempotency key: $idempotencyKey');

    final response = await _apiClient.post(
      url: '$_baseUrl/deposit',
      additionalHeaders: {'Idempotency-Key': idempotencyKey},
      body: {
        'wallet': request.senderPhoneNumber,
        'operator': 'wave-ci',
        'restrict_payer_mobile': '+225${request.receiverPhoneNumber}',
        'montant_a_debiter_operateur': request.amount,
        // 'error_url': '',
        // 'success_url': '',
      },
      context: 'Wave deposit',
    );

    return _parseDepositResponse(response);
  }

  @override
  Future<TransactionResult> processTransfer(TransferRequest request) async {
    log('WaveProviderService: Processing transfer for ${request.amount}');

    final response = await _apiClient.post(
      url: '$_baseUrl/withdrawal',
      // additionalHeaders: {
      //   'idempotency-key': getIdempotencyKey(request),
      // },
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
      throw ServerException(
        message: 'Serveur indisponible',
        error:
            'La réponse de l\'API Wave ne contient pas les données requises (reference ou launch_url)',
        context: '_parseDepositResponse dans WaveProviderService',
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
    final statusStr = response.get<String>("status");

    if (transactionId == null) {
      throw ServerException(
        message: 'Serveur indisponible',
        error:
            'La réponse de l\'API Wave ne contient pas l\'identifiant de transaction (reference) ou le statut',
        context: '_parseTransferResponse dans WaveProviderService',
      );
    }

    log(
      'WaveProviderService: Transfer successful, transaction: $transactionId',
    );

    // Map API status string to TransactionStatus enum
    final status = _mapStatusToEnum(statusStr);

    return TransactionResult(
      status: status,
      transactionId: transactionId,
      timestamp: DateTime.now(),
    );
  }

  @override
  Future<TransactionResult> checkDepositStatus(String transactionId) async {
    log('WaveProviderService: Checking deposit status for $transactionId');

    final response = await _apiClient.get(
      url: '$_baseUrl/transaction/detail/$transactionId',
      context: 'Wave check deposit status',
    );

    final statusStr = response.get<String>('status');

    if (statusStr == null) {
      throw ServerException(
        message: 'Serveur indisponible',
        error:
            'La réponse de l\'API Wave ne contient pas le statut de la transaction',
        context: 'checkDepositStatus dans WaveProviderService',
      );
    }

    final status = _mapStatusToEnum(statusStr);

    log('WaveProviderService: Deposit status for $transactionId: $status');

    return TransactionResult(
      transactionId: transactionId,
      status: status,
      timestamp: DateTime.now(),
    );
  }

  /// Check deposit status with polling
  ///
  /// Polls the API until the transaction reaches a terminal state
  /// (succeeded, failed, or canceled) or max retries is reached.
  ///
  /// [transactionId] The transaction ID to check
  /// [maxRetries] Maximum number of polling attempts (default: 10)
  /// [retryDelay] Delay between polling attempts (default: 2 seconds)
  Future<TransactionResult> checkDepositStatusWithPolling(
    String transactionId, {
    int maxRetries = 10,
    Duration retryDelay = const Duration(seconds: 2),
  }) async {
    log('WaveProviderService: Starting polling for transaction $transactionId');

    for (int i = 0; i < maxRetries; i++) {
      log('WaveProviderService: Polling attempt ${i + 1}/$maxRetries');

      try {
        final result = await checkDepositStatus(transactionId);

        // Check if we've reached a terminal state
        if (result.status == TransactionStatus.succeeded ||
            result.status == TransactionStatus.failed ||
            result.status == TransactionStatus.canceled) {
          log('WaveProviderService: Terminal state reached: ${result.status}');
          return result;
        }

        // If not terminal and not the last retry, wait before next attempt
        if (i < maxRetries - 1) {
          log(
            'WaveProviderService: Transaction still ${result.status}, waiting ${retryDelay.inSeconds}s',
          );
          await Future.delayed(retryDelay);
        } else {
          // Last retry and still not terminal
          log(
            'WaveProviderService: Max retries reached, returning current status',
          );
          return result;
        }
      } catch (e) {
        log('WaveProviderService: Error during polling attempt ${i + 1}: $e');

        // If it's the last retry, rethrow the error
        if (i == maxRetries - 1) {
          rethrow;
        }

        // Otherwise wait and retry
        await Future.delayed(retryDelay);
      }
    }

    // Should never reach here, but just in case
    throw ServerException(
      message: 'Impossible de vérifier le statut du dépôt',
      error: 'Nombre maximum de tentatives atteint',
      context: 'checkDepositStatusWithPolling dans WaveProviderService',
    );
  }

  /// Maps API status string to TransactionStatus enum
  TransactionStatus _mapStatusToEnum(String? statusStr) {
    switch (statusStr?.toLowerCase()) {
      case 'succeeded':
      case 'success':
      case 'completed':
        return TransactionStatus.succeeded;
      case 'pending':
        return TransactionStatus.pending;
      case 'in_progress':
      case 'processing':
        return TransactionStatus.inProgress;
      case 'failed':
      case 'error':
        return TransactionStatus.failed;
      default:
        return TransactionStatus.pending;
    }
  }
}

String generateSimpleIdempotencyKey() {
  var uuid = const Uuid();
  return uuid.v4();
}
