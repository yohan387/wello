import 'package:welloo_sdk/src/common/dto/request.dart';
import 'package:welloo_sdk/src/common/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/deposit/data/providers/interface.dart';

abstract interface class IWithdrawProvider {
  String get name;

  String get logo;

  bool canHandle(WithdrawRequest request);

  Future<WaveDepositResult> processWithdraw(WithdrawRequest request);

  Future<bool> cancelPayment(String transactionID);
}

abstract interface class ITransfertProvider {
  String get name;

  String get logo;

  bool canHandle(TransfertRequest request);

  Future<TransactionResult> processTransfert(TransfertRequest request);

  Future<bool> cancelTransfert(String transactionID);
}

abstract interface class IPaymentProvider {
  String get name;

  String get logo;

  bool canHandle(PaymentRequest request);

  Future<TransactionResult> processPayment(PaymentRequest request);

  Future<bool> cancelPayment(String transactionID);
}
