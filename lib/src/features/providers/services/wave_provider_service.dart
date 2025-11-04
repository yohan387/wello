import 'package:uuid/uuid.dart';
import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/providers/services/_provider_service_interface.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';
import 'package:welloo_sdk/src/shared/network/api_response.dart';

/// Wave provider service implementation
class WaveProviderService extends BaseProviderService {
  static const String _baseUrl =
      'https://api-transaction-dev.finapay.net/api/service-transaction/v2';

  final ApiClient _apiClient;

  WaveProviderService({required ApiClient apiClient, super.idempotencyService})
    : _apiClient = apiClient,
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
    final idempotencyKey = generateSimpleIdempotencyKey();

    final response = await _apiClient.post(
      url: '$_baseUrl/deposit',
      headers: {'Idempotency-Key': idempotencyKey},
      body: {
        'wallet': request.senderPhoneNumber,
        'operator': 'wave-ci',
        'restrict_payer_mobile': '+225${request.receiverPhoneNumber}',
        'montant_a_debiter_operateur': request.amount,
      },
      context: 'Wave deposit',
      authenticated: true,
    );

    return _parseDepositResponse(response);
  }

  @override
  Future<TransactionResult> processTransfer(TransferRequest request) async {
    final idempotencyKey = generateSimpleIdempotencyKey();
    final response = await _apiClient.post(
      url: '$_baseUrl/withdrawal',
      headers: {'Idempotency-Key': idempotencyKey},
      body: {
        "operator": "wave-ci",
        "restrict_payer_mobile": "+225${request.recipientPhoneNumber}",
        "montant_a_crediter_operateur": request.amount,
        "wallet": request.senderPhoneNumber,
      },
      context: 'Wave transfer',
      authenticated: true,
    );
    return _parseTransferResponse(response);
  }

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

    return WaveDepositResult(
      transactionId: transactionId,
      status: TransactionStatus.inProgress,
      launchUrl: launchUrl,
      timestamp: DateTime.now(),
    );
  }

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

    final status = _mapStatusToEnum(statusStr);

    return TransactionResult(
      status: status,
      transactionId: transactionId,
      timestamp: DateTime.now(),
    );
  }

  @override
  Future<TransactionResult> checkTransactionStatus(String transactionId) async {
    final response = await _apiClient.get(
      url: '$_baseUrl/transaction/detail/$transactionId',
      headers: {},
      context: 'Wave check transaction status',
      authenticated: true,
    );

    final statusStr = response.get<String>('status');

    if (statusStr == null) {
      throw ServerException(
        message: 'Serveur indisponible',
        error:
            'La réponse de l\'API Wave ne contient pas le statut de la transaction',
        context: 'checkTransactionStatus dans WaveProviderService',
      );
    }

    final status = _mapStatusToEnum(statusStr);

    return TransactionResult(
      transactionId: transactionId,
      status: status,
      timestamp: DateTime.now(),
    );
  }

  @override
  @Deprecated('Use checkTransactionStatus instead')
  Future<TransactionResult> checkDepositStatus(String transactionId) async {
    return checkTransactionStatus(transactionId);
  }

  Future<TransactionResult> checkDepositStatusWithPolling(
    String transactionId, {
    int maxRetries = 10,
    Duration retryDelay = const Duration(seconds: 2),
  }) async {
    for (int i = 0; i < maxRetries; i++) {
      try {
        final result = await checkDepositStatus(transactionId);

        if (result.status == TransactionStatus.succeeded ||
            result.status == TransactionStatus.failed ||
            result.status == TransactionStatus.canceled) {
          return result;
        }

        if (i < maxRetries - 1) {
          await Future.delayed(retryDelay);
        } else {
          return result;
        }
      } catch (e) {
        if (i == maxRetries - 1) {
          rethrow;
        }
        await Future.delayed(retryDelay);
      }
    }

    throw ServerException(
      message: 'Impossible de vérifier le statut du dépôt',
      error: 'Nombre maximum de tentatives atteint',
      context: 'checkDepositStatusWithPolling dans WaveProviderService',
    );
  }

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
