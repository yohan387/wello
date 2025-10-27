import 'package:welloo_sdk/src/common/entities/transaction_result.dart';
import 'package:welloo_sdk/src/common/interfaces/provider_meta_data.dart';

/// Base interface for all transaction providers
/// [TRequest] - The request type (DepositRequest, WithdrawRequest, etc.)
/// [TResult] - The result type (DepositResult, WithdrawResult, etc.)
abstract interface class ITransactionProvider<TRequest, TResult extends TransactionResult> {
  /// Provider metadata (name, logo, config)
  ProviderMetaData? get metaData;
  set metaData(ProviderMetaData value);

  /// Check if this provider can handle the given request
  bool canHandle(TRequest request);

  /// Process the transaction
  Future<TResult> process(TRequest request);

  /// Cancel a transaction by ID
  Future<bool> cancel(String transactionId);
}
