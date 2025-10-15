final class PaymentRequest {}

final class DepositRequest {
  final String providerName;

  DepositRequest({required this.providerName});
}

final class TransfertRequest {}

final class WithdrawRequest {}
