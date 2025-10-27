import 'dart:developer';

import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/core/models/provider_metadata.dart';
import 'package:welloo_sdk/src/core/models/transaction_request.dart';
import 'package:welloo_sdk/src/core/models/transaction_result.dart';
import 'package:welloo_sdk/src/core/models/transaction_type.dart';
import 'package:welloo_sdk/src/core/services/provider_service.dart';

/// MTN Mobile Money provider service implementation
class MtnProviderService extends BaseProviderService {
  final http.Client _httpClient;

  MtnProviderService({required http.Client httpClient})
      : _httpClient = httpClient,
        super(
          ProviderMetadata(
            code: 'OP001',
            displayName: 'MTN Mobile Money',
            logoUrl: '',
            capabilities: {
              TransactionType.deposit,
              TransactionType.withdraw,
              TransactionType.payment,
              TransactionType.transfer,
            },
            fees: 0.0,
            commission: 0.0,
            usePercentageForCommission: false,
            isAvailable: true,
          ),
        );

  @override
  Future<DepositResult> processDeposit(DepositRequest request) async {
    try {
      log('MtnProviderService: Processing deposit for ${request.amount}');

      // TODO: Implement MTN Mobile Money deposit API call
      // For now, return a mock result with USSD code

      final ussdCode = '*133#';

      return MtnDepositResult(
        transactionId: 'mtn_${DateTime.now().millisecondsSinceEpoch}',
        status: TransactionStatus.inProgress,
        ussdCode: ussdCode,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      log('MtnProviderService: Deposit failed: $e');
      rethrow;
    }
  }

  @override
  Future<WithdrawResult> processWithdraw(WithdrawRequest request) async {
    try {
      log('MtnProviderService: Processing withdraw for ${request.amount}');

      return WithdrawResult(
        transactionId: 'mtn_withdraw_${DateTime.now().millisecondsSinceEpoch}',
        status: TransactionStatus.inProgress,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      log('MtnProviderService: Withdraw failed: $e');
      rethrow;
    }
  }

  @override
  Future<PaymentResult> processPayment(PaymentRequest request) async {
    try {
      log('MtnProviderService: Processing payment for ${request.amount}');

      return PaymentResult(
        transactionId: 'mtn_payment_${DateTime.now().millisecondsSinceEpoch}',
        status: TransactionStatus.inProgress,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      log('MtnProviderService: Payment failed: $e');
      rethrow;
    }
  }

  @override
  Future<TransferResult> processTransfer(TransferRequest request) async {
    try {
      log('MtnProviderService: Processing transfer for ${request.amount}');

      return TransferResult(
        transactionId: 'mtn_transfer_${DateTime.now().millisecondsSinceEpoch}',
        status: TransactionStatus.inProgress,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      log('MtnProviderService: Transfer failed: $e');
      rethrow;
    }
  }
}
