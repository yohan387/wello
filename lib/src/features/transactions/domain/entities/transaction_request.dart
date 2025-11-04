import 'package:equatable/equatable.dart';

/// Base class for all transaction requests
abstract class TransactionRequest extends Equatable {
  final String providerCode;
  final int amount; // Amount in FCFA (not cents)
  final String? idempotencyKey; // Clé d'idempotence pour éviter les doubles transactions

  const TransactionRequest({
    required this.providerCode,
    required this.amount,
    this.idempotencyKey,
  });

  @override
  List<Object?> get props => [providerCode, amount, idempotencyKey];

  /// Retourne les données de la requête sous forme de Map pour le hashing
  Map<String, dynamic> toIdempotencyData();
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
    super.idempotencyKey,
  });

  @override
  List<Object?> get props => [
        ...super.props,
        senderPhoneNumber,
        receiverPhoneNumber,
      ];

  @override
  Map<String, dynamic> toIdempotencyData() {
    return {
      'providerCode': providerCode,
      'amount': amount,
      'senderPhoneNumber': senderPhoneNumber,
      'receiverPhoneNumber': receiverPhoneNumber,
      'type': 'deposit',
    };
  }

  DepositRequest copyWithNewIdempotencyKey() {
    return DepositRequest(
      providerCode: providerCode,
      amount: amount,
      senderPhoneNumber: senderPhoneNumber,
      receiverPhoneNumber: receiverPhoneNumber,
      idempotencyKey: 'retry-${DateTime.now().millisecondsSinceEpoch}',
    );
  }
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
    super.idempotencyKey,
  });

  @override
  List<Object?> get props => [
        ...super.props,
        payerPhoneNumber,
        merchantId,
        reference,
      ];

  @override
  Map<String, dynamic> toIdempotencyData() {
    return {
      'providerCode': providerCode,
      'amount': amount,
      'payerPhoneNumber': payerPhoneNumber,
      'merchantId': merchantId,
      'reference': reference,
      'type': 'payment',
    };
  }

  PaymentRequest copyWithNewIdempotencyKey() {
    return PaymentRequest(
      providerCode: providerCode,
      amount: amount,
      payerPhoneNumber: payerPhoneNumber,
      merchantId: merchantId,
      reference: reference,
      idempotencyKey: 'retry-${DateTime.now().millisecondsSinceEpoch}',
    );
  }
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
    super.idempotencyKey,
  });

  @override
  List<Object?> get props => [
        ...super.props,
        senderPhoneNumber,
        recipientPhoneNumber,
        message,
      ];

  @override
  Map<String, dynamic> toIdempotencyData() {
    return {
      'providerCode': providerCode,
      'amount': amount,
      'senderPhoneNumber': senderPhoneNumber,
      'recipientPhoneNumber': recipientPhoneNumber,
      'message': message,
      'type': 'transfer',
    };
  }

  TransferRequest copyWithNewIdempotencyKey() {
    return TransferRequest(
      providerCode: providerCode,
      amount: amount,
      senderPhoneNumber: senderPhoneNumber,
      recipientPhoneNumber: recipientPhoneNumber,
      message: message,
      idempotencyKey: 'retry-${DateTime.now().millisecondsSinceEpoch}',
    );
  }
}
