import 'package:equatable/equatable.dart';

/// Base class for all transaction requests
abstract class TransactionRequest extends Equatable {
  final String providerCode;
  final int amount; // Amount in cents

  const TransactionRequest({
    required this.providerCode,
    required this.amount,
  });

  @override
  List<Object?> get props => [providerCode, amount];
}

/// Request for deposit transaction
class DepositRequest extends TransactionRequest {
  final String senderPhoneNumber;
  final String receiverPhoneNumber;

  const DepositRequest({
    required super.providerCode,
    required super.amount,
    required this.senderPhoneNumber,
    required this.receiverPhoneNumber,
  });

  @override
  List<Object?> get props => [
        ...super.props,
        senderPhoneNumber,
        receiverPhoneNumber,
      ];
}

/// Request for withdraw transaction
class WithdrawRequest extends TransactionRequest {
  final String senderPhoneNumber;
  final String recipientPhoneNumber;

  const WithdrawRequest({
    required super.providerCode,
    required super.amount,
    required this.senderPhoneNumber,
    required this.recipientPhoneNumber,
  });

  @override
  List<Object?> get props => [
        ...super.props,
        senderPhoneNumber,
        recipientPhoneNumber,
      ];
}

/// Request for payment transaction
class PaymentRequest extends TransactionRequest {
  final String payerPhoneNumber;
  final String merchantId;
  final String? reference;

  const PaymentRequest({
    required super.providerCode,
    required super.amount,
    required this.payerPhoneNumber,
    required this.merchantId,
    this.reference,
  });

  @override
  List<Object?> get props => [
        ...super.props,
        payerPhoneNumber,
        merchantId,
        reference,
      ];
}

/// Request for transfer transaction
class TransferRequest extends TransactionRequest {
  final String senderPhoneNumber;
  final String recipientPhoneNumber;
  final String? message;

  const TransferRequest({
    required super.providerCode,
    required super.amount,
    required this.senderPhoneNumber,
    required this.recipientPhoneNumber,
    this.message,
  });

  @override
  List<Object?> get props => [
        ...super.props,
        senderPhoneNumber,
        recipientPhoneNumber,
        message,
      ];
}
