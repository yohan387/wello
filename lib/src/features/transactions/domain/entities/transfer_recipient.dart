import 'package:equatable/equatable.dart';

enum TransferStatus {
  pending,
  processing,
  success,
  failed,
}

class TransferRecipient extends Equatable {
  final String phoneNumber;
  final String displayName;
  final int amount;
  final TransferStatus status;
  final String? transactionId;
  final String? errorMessage;

  const TransferRecipient({
    required this.phoneNumber,
    required this.displayName,
    required this.amount,
    this.status = TransferStatus.pending,
    this.transactionId,
    this.errorMessage,
  });

  TransferRecipient copyWith({
    String? phoneNumber,
    String? displayName,
    int? amount,
    TransferStatus? status,
    String? transactionId,
    String? errorMessage,
  }) {
    return TransferRecipient(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      displayName: displayName ?? this.displayName,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      transactionId: transactionId ?? this.transactionId,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        phoneNumber,
        displayName,
        amount,
        status,
        transactionId,
        errorMessage,
      ];
}
