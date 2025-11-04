/// Data collected during transaction flow
class TransactionFlowData {
  final String providerCode;
  final String phoneNumber;
  final int amount;
  final String? additionalData;

  const TransactionFlowData({
    required this.providerCode,
    required this.phoneNumber,
    required this.amount,
    this.additionalData,
  });
}
