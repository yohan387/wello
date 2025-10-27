import 'package:equatable/equatable.dart';

/// Status of a transaction
enum TransactionStatus {
  pending,
  inProgress,
  succeeded,
  failed,
  canceled,
}

/// Base class for all transaction results
class TransactionResult extends Equatable {
  final String transactionId;
  final TransactionStatus status;
  final String? errorMessage;
  final DateTime timestamp;

  TransactionResult({
    required this.transactionId,
    required this.status,
    this.errorMessage,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  @override
  List<Object?> get props => [transactionId, status, errorMessage, timestamp];

  /// Factory for canceled transaction
  factory TransactionResult.canceled() {
    return TransactionResult(
      transactionId: 'canceled',
      status: TransactionStatus.canceled,
      timestamp: DateTime.now(),
    );
  }
}

/// Result specific to deposit transactions
class DepositResult extends TransactionResult {
  DepositResult({
    required super.transactionId,
    required super.status,
    super.errorMessage,
    super.timestamp,
  });

  factory DepositResult.canceled() {
    return DepositResult(
      transactionId: 'canceled',
      status: TransactionStatus.canceled,
      timestamp: DateTime.now(),
    );
  }
}

/// Wave-specific deposit result with launch URL
class WaveDepositResult extends DepositResult {
  final String launchUrl;

  WaveDepositResult({
    required super.transactionId,
    required super.status,
    required this.launchUrl,
    super.errorMessage,
    super.timestamp,
  });

  @override
  List<Object?> get props => [...super.props, launchUrl];
}

/// MTN-specific deposit result with USSD code
class MtnDepositResult extends DepositResult {
  final String ussdCode;

  MtnDepositResult({
    required super.transactionId,
    required super.status,
    required this.ussdCode,
    super.errorMessage,
    super.timestamp,
  });

  @override
  List<Object?> get props => [...super.props, ussdCode];
}

/// Orange-specific deposit result with payment token
class OrangeDepositResult extends DepositResult {
  final String paymentToken;

  OrangeDepositResult({
    required super.transactionId,
    required super.status,
    required this.paymentToken,
    super.errorMessage,
    super.timestamp,
  });

  @override
  List<Object?> get props => [...super.props, paymentToken];
}

/// Result specific to withdraw transactions
class WithdrawResult extends TransactionResult {
  WithdrawResult({
    required super.transactionId,
    required super.status,
    super.errorMessage,
    super.timestamp,
  });

  factory WithdrawResult.canceled() {
    return WithdrawResult(
      transactionId: 'canceled',
      status: TransactionStatus.canceled,
      timestamp: DateTime.now(),
    );
  }
}

/// Result specific to payment transactions
class PaymentResult extends TransactionResult {
  final String? receiptUrl;

  PaymentResult({
    required super.transactionId,
    required super.status,
    this.receiptUrl,
    super.errorMessage,
    super.timestamp,
  });

  @override
  List<Object?> get props => [...super.props, receiptUrl];

  factory PaymentResult.canceled() {
    return PaymentResult(
      transactionId: 'canceled',
      status: TransactionStatus.canceled,
      timestamp: DateTime.now(),
    );
  }
}

/// Result specific to transfer transactions
class TransferResult extends TransactionResult {
  TransferResult({
    required super.transactionId,
    required super.status,
    super.errorMessage,
    super.timestamp,
  });

  factory TransferResult.canceled() {
    return TransferResult(
      transactionId: 'canceled',
      status: TransactionStatus.canceled,
      timestamp: DateTime.now(),
    );
  }
}
