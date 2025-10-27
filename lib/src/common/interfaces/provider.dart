import 'package:welloo_sdk/src/common/dto/request.dart';
import 'package:welloo_sdk/src/common/entities/transaction_result.dart';
import 'package:welloo_sdk/src/common/interfaces/base_provider.dart';

/// Withdraw provider interface - extends base transaction provider
abstract interface class IWithdrawProvider
    implements ITransactionProvider<WithdrawRequest, WithdrawResult> {
  // Withdraw-specific methods can be added here if needed
}

/// Transfer provider interface - extends base transaction provider
abstract interface class ITransferProvider
    implements ITransactionProvider<TransfertRequest, TransferResult> {
  // Transfer-specific methods can be added here if needed
}

/// Payment provider interface - extends base transaction provider
abstract interface class IPaymentProvider
    implements ITransactionProvider<PaymentRequest, PaymentResult> {
  // Payment-specific methods can be added here if needed
}
