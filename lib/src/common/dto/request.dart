final class PaymentRequest {}

final class DepositRequest {
  final String providerName;
  final String senderPhoneNumber;
  final String receiverPhoneNumber;
  final int sentAmount;

  DepositRequest({
    required this.providerName,
    required this.senderPhoneNumber,
    required this.receiverPhoneNumber,
    required this.sentAmount,
  });
}

final class TransfertRequest {}

final class WithdrawRequest {}
