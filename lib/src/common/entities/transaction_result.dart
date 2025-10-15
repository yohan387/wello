import 'package:welloo_sdk/src/common/enums/transaction_status.dart';

class TransactionResult {
  final TransactionStatus status;
  final String transactionId;

  TransactionResult({required this.status, required this.transactionId});
}
