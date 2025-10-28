/// Enum representing different types of transactions
enum TransactionType {
  deposit('DEP', 'Dépôt'),
  withdraw('WDL', 'Retrait'),
  payment('PAY', 'Paiement'),
  transfer('TRF', 'Transfert');

  final String code;
  final String label;

  const TransactionType(this.code, this.label);

  /// Get transaction type from code
  static TransactionType? fromCode(String code) {
    return TransactionType.values.firstWhere(
      (type) => type.code == code,
      orElse: () => TransactionType.deposit,
    );
  }

  /// Get backend API parameter name for this transaction type
  String get apiParam {
    switch (this) {
      case TransactionType.deposit:
        return 'deposit';
      case TransactionType.withdraw:
        return 'withdrawal';
      case TransactionType.payment:
        return 'paiement';
      case TransactionType.transfer:
        return 'transfert';
    }
  }
}
