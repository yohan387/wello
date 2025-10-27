import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/common/others/enums.dart';

class TransactionResult extends Equatable {
  final String transactionId;
  final TransactionStatus status;
  final String? errorMessage;

  const TransactionResult({
    required this.transactionId,
    required this.status,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [transactionId, status, errorMessage];
}

// Sealed type for deposit-specific results
sealed class DepositResult extends TransactionResult {
  const DepositResult({
    required super.transactionId,
    required super.status,
    super.errorMessage,
  });
}

// Provider-specific deposit result implementations
final class WaveDepositResult extends DepositResult {
  final String launchUrl;

  const WaveDepositResult({
    required super.transactionId,
    required super.status,
    required this.launchUrl,
    super.errorMessage,
  });

  @override
  List<Object?> get props => [...super.props, launchUrl];
}

final class MtnDepositResult extends DepositResult {
  final String ussdCode;

  const MtnDepositResult({
    required super.transactionId,
    required super.status,
    required this.ussdCode,
    super.errorMessage,
  });

  @override
  List<Object?> get props => [...super.props, ussdCode];
}

final class OrangeDepositResult extends DepositResult {
  final String paymentToken;

  const OrangeDepositResult({
    required super.transactionId,
    required super.status,
    required this.paymentToken,
    super.errorMessage,
  });

  @override
  List<Object?> get props => [...super.props, paymentToken];
}

// Sealed type for withdraw-specific results
sealed class WithdrawResult extends TransactionResult {
  const WithdrawResult({
    required super.transactionId,
    required super.status,
    super.errorMessage,
  });
}

// Sealed type for payment-specific results
sealed class PaymentResult extends TransactionResult {
  const PaymentResult({
    required super.transactionId,
    required super.status,
    super.errorMessage,
  });
}

// Sealed type for transfer-specific results
sealed class TransferResult extends TransactionResult {
  const TransferResult({
    required super.transactionId,
    required super.status,
    super.errorMessage,
  });
}
