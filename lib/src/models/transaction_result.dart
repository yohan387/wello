import 'package:equatable/equatable.dart';

/// Status of a transaction
enum TransactionStatus { pending, inProgress, succeeded, failed, canceled }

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

  /// Factory for failed transaction with error message
  factory TransactionResult.failed(String? message) {
    return TransactionResult(
      transactionId: 'failed',
      status: TransactionStatus.failed,
      errorMessage: message,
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
