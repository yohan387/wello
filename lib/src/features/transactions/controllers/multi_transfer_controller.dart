import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transfer_recipient.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/multi_transfer_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/providers/services/_provider_service_interface.dart';

class MultiTransferController extends ChangeNotifier {
  List<TransferRecipient> _recipients = [];
  final IProviderService _providerService;
  final String _senderPhoneNumber;
  final String _providerCode;

  List<TransferRecipient> get recipients => _recipients;

  MultiTransferController({
    required List<TransferRecipient> recipients,
    required IProviderService providerService,
    required String senderPhoneNumber,
    required String providerCode,
  }) : _providerService = providerService,
       _senderPhoneNumber = senderPhoneNumber,
       _providerCode = providerCode {
    _recipients.addAll(recipients);
  }

  // ========== Main Processing ==========

  Future<MultiTransferResult> processAllTransfers() async {
    log(
      'MultiTransferController: Starting ${_recipients.length} transfers in parallel',
    );

    // Notify initial state to update UI
    notifyListeners();

    // Capture list snapshot to avoid issues with list mutations during iteration
    final recipientsSnapshot = List<TransferRecipient>.from(_recipients);

    await Future.wait(
      recipientsSnapshot.map((recipient) => _processSingleTransfer(recipient)),
      eagerError: false,
    );

    log('MultiTransferController: All transfers completed');
    return _buildResult();
  }

  // ========== Individual Transfer Processing ==========

  Future<void> _processSingleTransfer(TransferRecipient recipient) async {
    // Skip if already successful but still notify UI
    if (recipient.status == TransferStatus.success) {
      log(
        'MultiTransferController: Transfer to ${recipient.phoneNumber} already succeeded, skipping',
      );
      notifyListeners();
      return;
    }

    _updateRecipientStatus(recipient, TransferStatus.processing);

    try {
      final request = TransferRequest(
        providerCode: _providerCode,
        amount: recipient.amount,
        senderPhoneNumber: _senderPhoneNumber,
        recipientPhoneNumber: recipient.phoneNumber,
        idempotencyKey:
            'retry-${DateTime.now().millisecondsSinceEpoch}-${recipient.phoneNumber}',
      );

      final result = await _providerService.process(request);

      if (result.status == TransactionStatus.succeeded) {
        _updateRecipientSuccess(recipient, result.transactionId);
      } else {
        _updateRecipientFailure(
          recipient,
          result.errorMessage ?? 'Transfer échoué',
        );
      }
    } catch (e) {
      log(
        'MultiTransferController: Transfer to ${recipient.phoneNumber} échoué: $e',
      );
      _updateRecipientFailure(recipient, e.toString());
    }
  }

  // ========== Status Updates ==========

  void _updateRecipientStatus(
    TransferRecipient recipient,
    TransferStatus status,
  ) {
    final index = _recipients.indexWhere(
      (r) => r.phoneNumber == recipient.phoneNumber,
    );
    if (index != -1) {
      // Create a new list to ensure ChangeNotifier detects the change
      _recipients = List.from(_recipients);
      _recipients[index] = recipient.copyWith(status: status);
      notifyListeners();
      log(
        'MultiTransferController: Updated ${recipient.phoneNumber} to status: $status',
      );
    }
  }

  void _updateRecipientSuccess(
    TransferRecipient recipient,
    String transactionId,
  ) {
    final index = _recipients.indexWhere(
      (r) => r.phoneNumber == recipient.phoneNumber,
    );
    if (index != -1) {
      // Create a new list to ensure ChangeNotifier detects the change
      _recipients = List.from(_recipients);
      _recipients[index] = recipient.copyWith(
        status: TransferStatus.success,
        transactionId: transactionId,
      );
      log(
        'MultiTransferController: Transfer to ${recipient.phoneNumber} succeeded: $transactionId',
      );
      notifyListeners();
    }
  }

  void _updateRecipientFailure(
    TransferRecipient recipient,
    String errorMessage,
  ) {
    final index = _recipients.indexWhere(
      (r) => r.phoneNumber == recipient.phoneNumber,
    );
    if (index != -1) {
      // Create a new list to ensure ChangeNotifier detects the change
      _recipients = List.from(_recipients);
      _recipients[index] = recipient.copyWith(
        status: TransferStatus.failed,
        errorMessage: errorMessage,
      );
      log(
        'MultiTransferController: Transfer to ${recipient.phoneNumber} failed: $errorMessage',
      );
      notifyListeners();
    }
  }

  // ========== Result Building ==========

  MultiTransferResult _buildResult() {
    final hasAllSucceeded = _recipients.every(
      (r) => r.status == TransferStatus.success,
    );
    final hasAllFailed = _recipients.every(
      (r) => r.status == TransferStatus.failed,
    );

    TransactionStatus overallStatus;
    if (hasAllSucceeded) {
      overallStatus = TransactionStatus.succeeded;
    } else if (hasAllFailed) {
      overallStatus = TransactionStatus.failed;
    } else {
      overallStatus = TransactionStatus.succeeded;
    }

    return MultiTransferResult(
      recipients: List.from(_recipients),
      status: overallStatus,
      errorMessage: hasAllFailed ? 'All transfers failed' : null,
    );
  }
}
