import 'package:welloo_sdk/src/models/provider_metadata.dart';
import 'package:welloo_sdk/src/models/transaction_request.dart';
import 'package:welloo_sdk/src/models/transaction_result.dart';
import 'package:welloo_sdk/src/models/transaction_type.dart';

/// Abstract interface for all provider services
abstract class IProviderService {
  /// Provider metadata including capabilities
  ProviderMetadata get metadata;

  /// Check if this provider can handle the given request
  bool canHandle(TransactionRequest request);

  /// Process a transaction request
  Future<TransactionResult> process(TransactionRequest request);

  /// Cancel a transaction by ID
  Future<bool> cancel(String transactionId);
}

/// Base class for provider services with common functionality
abstract class BaseProviderService implements IProviderService {
  final ProviderMetadata _metadata;

  BaseProviderService(this._metadata);

  @override
  ProviderMetadata get metadata => _metadata;

  @override
  bool canHandle(TransactionRequest request) {
    // Check if provider code matches
    if (request.providerCode != metadata.code) {
      return false;
    }

    // Check if provider supports the transaction type based on request type
    if (request is DepositRequest) {
      return metadata.supports(TransactionType.deposit);
    } else if (request is WithdrawRequest) {
      return metadata.supports(TransactionType.withdraw);
    } else if (request is PaymentRequest) {
      return metadata.supports(TransactionType.payment);
    } else if (request is TransferRequest) {
      return metadata.supports(TransactionType.transfer);
    }

    return false;
  }

  @override
  Future<bool> cancel(String transactionId) async {
    // Default implementation - providers can override
    return false;
  }

  @override
  Future<TransactionResult> process(TransactionRequest request) async {
    if (request is DepositRequest) {
      return await processDeposit(request);
    } else if (request is WithdrawRequest) {
      return await processWithdraw(request);
    } else if (request is PaymentRequest) {
      return await processPayment(request);
    } else if (request is TransferRequest) {
      return await processTransfer(request);
    }

    throw UnsupportedError(
      'Transaction type ${request.runtimeType} not supported',
    );
  }

  /// Process deposit transaction (override in subclasses that support it)
  Future<TransactionResult> processDeposit(DepositRequest request) {
    throw UnimplementedError(
      'Deposit not supported by ${metadata.displayName}',
    );
  }

  /// Process withdraw transaction (override in subclasses that support it)
  Future<TransactionResult> processWithdraw(WithdrawRequest request) {
    throw UnimplementedError(
      'Withdraw not supported by ${metadata.displayName}',
    );
  }

  /// Process payment transaction (override in subclasses that support it)
  Future<TransactionResult> processPayment(PaymentRequest request) {
    throw UnimplementedError(
      'Payment not supported by ${metadata.displayName}',
    );
  }

  /// Process transfer transaction (override in subclasses that support it)
  Future<TransactionResult> processTransfer(TransferRequest request) {
    throw UnimplementedError(
      'Transfer not supported by ${metadata.displayName}',
    );
  }
}
