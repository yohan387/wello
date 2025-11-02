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

/// Wello provider service implementation

class WelloProviderService extends BaseProviderService {
  static const String _baseUrl =
      'https://api-transaction-dev.finapay.net/api/service-transaction/v2';

  final ApiClient _apiClient;
  final IAuthTokenService _tokenService;

  WelloProviderService({
    required ApiClient apiClient,
    required IAuthTokenService tokenService,
    super.idempotencyService,
  })  : _apiClient = apiClient,
        _tokenService = tokenService,
        super(
          ProviderMetadata(
            code: ProvidersCode.welloo,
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

    final token = await _tokenService.getValidAccessToken();

    final response = await _apiClient.post(
      url: '$_baseUrl/transfert',
      headers: {
        'Authorization': 'Bearer $token',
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
    final statusStr = response.get<String>("status");

    if (transactionReference == null) {
      throw ServerException(
        message: "Impossible d'initier le transfert",
        error: "Erreur de l'API Wello : Pas de référence de transaction",
        context: '_parseTransferResponse dans WelloProviderService',
      );
    }

    log(
      'WelloProviderService: Transfer successful, transaction: $transactionReference',
    );

    // Map API status string to TransactionStatus enum
    final status = _mapStatusToEnum(statusStr);

    return TransactionResult(
      status: status,
      transactionId: transactionReference,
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
