import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/core/models/transaction_request.dart';
import 'package:welloo_sdk/src/core/models/transaction_result.dart';
import 'package:welloo_sdk/src/core/models/transaction_type.dart';
import 'package:welloo_sdk/src/core/services/provider_registry.dart';
import 'package:welloo_sdk/src/core/views/transaction_flow.dart';
import 'package:welloo_sdk/src/infrastructure/dependencies.dart';

/// Welloo SDK V2 - Simplified MVC Architecture
class WellooSdkV2 {
  static bool _initialized = false;

  WellooSdkV2._internal();

  factory WellooSdkV2() {
    if (!_initialized) {
      throw Exception(
        'WellooSdk must be initialized. Call WellooSdk.init() first.',
      );
    }
    return WellooSdkV2._internal();
  }

  /// Initialize the SDK
  static Future<void> init() async {
    if (!_initialized) {
      await Dependencies.init();
      _initialized = true;
    }
  }

  /// Dispose SDK resources
  static Future<void> dispose() async {
    await Dependencies.dispose();
    _initialized = false;
  }

  /// Initialize deposit transaction flow
  Future<DepositResult> initDeposit({
    required BuildContext context,
    required String receiverPhoneNumber,
    String? accessToken,
  }) async {
    final result = await Navigator.of(context).push<DepositResult>(
      MaterialPageRoute(
        builder: (_) => TransactionFlow(
          transactionType: TransactionType.deposit,
          registry: sl<ProviderRegistry>(),
          accessToken: accessToken,
          buildRequest: (data) => DepositRequest(
            providerCode: data.providerCode,
            amount: data.amount,
            senderPhoneNumber: data.phoneNumber,
            receiverPhoneNumber: receiverPhoneNumber,
          ),
        ),
      ),
    );

    return result ?? DepositResult.canceled();
  }

  /// Initialize withdraw transaction flow
  Future<WithdrawResult> initWithdraw({
    required BuildContext context,
    required String senderPhoneNumber,
    String? accessToken,
  }) async {
    final result = await Navigator.of(context).push<WithdrawResult>(
      MaterialPageRoute(
        builder: (_) => TransactionFlow(
          transactionType: TransactionType.withdraw,
          registry: sl<ProviderRegistry>(),
          accessToken: accessToken,
          buildRequest: (data) => WithdrawRequest(
            providerCode: data.providerCode,
            amount: data.amount,
            senderPhoneNumber: senderPhoneNumber,
            recipientPhoneNumber: data.phoneNumber,
          ),
        ),
      ),
    );

    return result ?? WithdrawResult.canceled();
  }

  /// Initialize payment transaction flow
  Future<PaymentResult> initPayment({
    required BuildContext context,
    required String merchantId,
    String? accessToken,
  }) async {
    final result = await Navigator.of(context).push<PaymentResult>(
      MaterialPageRoute(
        builder: (_) => TransactionFlow(
          transactionType: TransactionType.payment,
          registry: sl<ProviderRegistry>(),
          accessToken: accessToken,
          buildRequest: (data) => PaymentRequest(
            providerCode: data.providerCode,
            amount: data.amount,
            payerPhoneNumber: data.phoneNumber,
            merchantId: merchantId,
          ),
        ),
      ),
    );

    return result ?? PaymentResult.canceled();
  }

  /// Initialize transfer transaction flow
  Future<TransferResult> initTransfer({
    required BuildContext context,
    required String senderPhoneNumber,
    String? accessToken,
  }) async {
    final result = await Navigator.of(context).push<TransferResult>(
      MaterialPageRoute(
        builder: (_) => TransactionFlow(
          transactionType: TransactionType.transfer,
          registry: sl<ProviderRegistry>(),
          accessToken: accessToken,
          buildRequest: (data) => TransferRequest(
            providerCode: data.providerCode,
            amount: data.amount,
            senderPhoneNumber: senderPhoneNumber,
            recipientPhoneNumber: data.phoneNumber,
          ),
        ),
      ),
    );

    return result ?? TransferResult.canceled();
  }
}
