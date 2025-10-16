import 'package:welloo_sdk/src/common/others/enums.dart';

class TransactionResult {
  final TransactionStatus status;
  final String transactionId;

  TransactionResult({required this.status, required this.transactionId});
}
