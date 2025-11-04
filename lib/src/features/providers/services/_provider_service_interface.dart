import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/shared/services/idempotency_service.dart';

/// Abstract interface for all provider services
abstract interface class IProviderService {
  /// Provider metadata including capabilities
  ProviderMetadata get metadata;

  /// Check if this provider can handle the given request
  bool canHandle(TransactionRequest request);

  /// Process a transaction request
  Future<TransactionResult> process(TransactionRequest request);

  /// Cancel a transaction by ID
  Future<bool> cancel(String transactionId);

  /// Check the status of a transaction (deposit, transfer, payment)
  Future<TransactionResult> checkTransactionStatus(String transactionId);

  /// Check the status of a deposit transaction
  /// @deprecated Use checkTransactionStatus instead
  @Deprecated('Use checkTransactionStatus instead')
  Future<TransactionResult> checkDepositStatus(String transactionId);
}

/// Base class for provider services with common functionality
abstract class BaseProviderService implements IProviderService {
  final ProviderMetadata _metadata;
  final IdempotencyService _idempotencyService;

  BaseProviderService(
    this._metadata, {
    IdempotencyService? idempotencyService,
  }) : _idempotencyService = idempotencyService ?? IdempotencyService();

  @override
  ProviderMetadata get metadata => _metadata;

  /// Récupère ou génère la clé d'idempotence pour la requête
  ///
  /// Si la requête possède déjà une clé, elle est retournée.
  /// Sinon, une nouvelle clé est générée de manière déterministe
  /// basée sur le contenu de la requête.
  String getIdempotencyKey(TransactionRequest request) {
    if (request.idempotencyKey != null && request.idempotencyKey!.isNotEmpty) {
      return request.idempotencyKey!;
    }

    return _idempotencyService.generateDeterministicKey(
      prefix: metadata.code.toLowerCase(),
      requestData: request.toIdempotencyData(),
    );
  }

  @override
  bool canHandle(TransactionRequest request) {
    if (request.providerCode != metadata.code) {
      return false;
    }

    if (request is DepositRequest) {
      return metadata.supports(TransactionType.deposit);
    } else if (request is PaymentRequest) {
      return metadata.supports(TransactionType.payment);
    } else if (request is TransferRequest) {
      return metadata.supports(TransactionType.transfer);
    }

    return false;
  }

  @override
  Future<bool> cancel(String transactionId) async {
    return false;
  }

  @override
  Future<TransactionResult> checkTransactionStatus(String transactionId) async {
    throw UnimplementedError(
      'Transaction status check not supported by ${metadata.displayName}',
    );
  }

  @override
  @Deprecated('Use checkTransactionStatus instead')
  Future<TransactionResult> checkDepositStatus(String transactionId) async {
    return checkTransactionStatus(transactionId);
  }

  @override
  Future<TransactionResult> process(TransactionRequest request) async {
    if (request is DepositRequest) {
      return await processDeposit(request);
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
