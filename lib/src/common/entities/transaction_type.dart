sealed class TransactionType {
  final String code;
  final String label;

  const TransactionType({required this.code, required this.label});
}

class DepositType extends TransactionType {
  const DepositType() : super(code: 'DEP', label: 'Dépôt');
}

class WithdrawalType extends TransactionType {
  const WithdrawalType() : super(code: 'WDL', label: 'Retrait');
}

class TransferType extends TransactionType {
  const TransferType() : super(code: 'TRF', label: 'Transfert');
}

class PaymentType extends TransactionType {
  const PaymentType() : super(code: 'PAY', label: 'Paiement');
}

class QrPageTransactionType extends TransactionType {
  const QrPageTransactionType() : super(code: 'PAY', label: 'Qr Code');
}

class TransactionDetailsType extends TransactionType {
  const TransactionDetailsType()
    : super(code: 'PAY', label: 'Détails transaction');
}

// Add more transaction types as needed
