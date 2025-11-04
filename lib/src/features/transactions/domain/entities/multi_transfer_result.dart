import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transfer_recipient.dart';

class MultiTransferResult extends TransactionResult {
  final List<TransferRecipient> recipients;
  final int successCount;
  final int failedCount;

  MultiTransferResult({
    required this.recipients,
    required super.status,
    super.errorMessage,
    super.timestamp,
  })  : successCount = recipients.where((r) => r.status == TransferStatus.success).length,
        failedCount = recipients.where((r) => r.status == TransferStatus.failed).length,
        super(transactionId: _generateMultiTransferId(recipients));

  static String _generateMultiTransferId(List<TransferRecipient> recipients) {
    final successIds = recipients
        .where((r) => r.transactionId != null)
        .map((r) => r.transactionId)
        .join(',');
    return successIds.isNotEmpty ? successIds : 'multi-transfer-${DateTime.now().millisecondsSinceEpoch}';
  }

  bool get hasAllSucceeded => failedCount == 0 && successCount == recipients.length;
  bool get hasAllFailed => successCount == 0 && failedCount == recipients.length;
  bool get hasPartialSuccess => successCount > 0 && failedCount > 0;

  @override
  List<Object?> get props => [...super.props, recipients, successCount, failedCount];

  factory MultiTransferResult.canceled() {
    return MultiTransferResult(
      recipients: [],
      status: TransactionStatus.canceled,
      timestamp: DateTime.now(),
    );
  }
}
