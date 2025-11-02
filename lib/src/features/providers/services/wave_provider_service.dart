import 'dart:developer';

import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/providers/services/_provider_service_interface.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/shared/data/i_auth_token_service.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';
import 'package:welloo_sdk/src/shared/network/api_response.dart';

/// Wave provider service implementation
class WaveProviderService extends BaseProviderService {
  static const String _baseUrl =
      'https://api-transaction-dev.finapay.net/api/service-transaction/v2';

  final ApiClient _apiClient;
  final IAuthTokenService _tokenService;

  WaveProviderService({
    required ApiClient apiClient,
    required IAuthTokenService tokenService,
    super.idempotencyService,
  }) : _apiClient = apiClient,
       _tokenService = tokenService,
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

    final token = await _tokenService.getValidAccessToken();

    final response = await _apiClient.post(
      url: '$_baseUrl/deposit',
      headers: {
        'Authorization': 'Bearer $token',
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

    final token = await _tokenService.getValidAccessToken();

    final response = await _apiClient.post(
      url: '$_baseUrl/withdrawal',
      headers: {
        'Authorization': 'Bearer $token',
        // 'idempotency-key': getIdempotencyKey(request),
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
