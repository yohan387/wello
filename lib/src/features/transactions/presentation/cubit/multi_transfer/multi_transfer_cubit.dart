import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transfer_recipient.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/multi_transfer_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/usecases/process_transaction_usecase.dart';

part 'multi_transfer_state.dart';

/// Cubit pour gérer les transferts multi-destinataires
///
/// Traite plusieurs transferts en parallèle et suit l'état de chacun
class MultiTransferCubit extends Cubit<MultiTransferState> {
  final ProcessTransactionUseCase _processTransactionUseCase;

  List<TransferRecipient> get recipients => state.recipients;
  String get senderPhoneNumber => state.senderPhoneNumber;
  String get providerCode => state.providerCode;

  MultiTransferCubit({
    required List<TransferRecipient> recipients,
    required ProcessTransactionUseCase processTransactionUseCase,
    required String senderPhoneNumber,
    required String providerCode,
  }) : _processTransactionUseCase = processTransactionUseCase,
       super(
         MultiTransferInitial(
           recipients: recipients,
           senderPhoneNumber: senderPhoneNumber,
           providerCode: providerCode,
         ),
       );

  /// Traite tous les transferts en parallèle
  Future<void> processAllTransfers() async {
    log(
      '🔍 DEBUG MultiTransfer - Début du traitement de ${state.recipients.length} transferts',
    );
    emit(
      MultiTransferProcessing(
        recipients: List.from(state.recipients),
        senderPhoneNumber: state.senderPhoneNumber,
        providerCode: state.providerCode,
      ),
    );

    final recipientsSnapshot = List<TransferRecipient>.from(state.recipients);

    await Future.wait(
      recipientsSnapshot.map((recipient) => _processSingleTransfer(recipient)),
      eagerError: false,
    );

    final result = _buildResult();
    emit(
      MultiTransferCompleted(
        recipients: state.recipients,
        senderPhoneNumber: state.senderPhoneNumber,
        providerCode: state.providerCode,
        result: result,
      ),
    );
  }

  /// Traite un transfert individuel
  Future<void> _processSingleTransfer(TransferRecipient recipient) async {
    if (recipient.status == TransferStatus.success) {
      emit(
        MultiTransferProcessing(
          recipients: List.from(state.recipients),
          senderPhoneNumber: state.senderPhoneNumber,
          providerCode: state.providerCode,
        ),
      );
      return;
    }

    _updateRecipientStatus(recipient, TransferStatus.processing);

    final request = TransferRequest(
      providerCode: state.providerCode,
      amount: recipient.amount,
      senderPhoneNumber: state.senderPhoneNumber,
      recipientPhoneNumber: recipient.phoneNumber,
      idempotencyKey:
          'retry-${DateTime.now().millisecondsSinceEpoch}-${recipient.phoneNumber}',
    );

    final result = await _processTransactionUseCase.execute(request);

    result.fold(
      (failure) {
        log('🔍 DEBUG MultiTransfer - Recipient: ${recipient.displayName}');
        log('🔍 DEBUG MultiTransfer - Erreur: ${failure.userMessage}');
        _updateRecipientFailure(recipient, failure.userMessage);
      },
      (transactionResult) {
        log('🔍 DEBUG MultiTransfer - Recipient: ${recipient.displayName}');
        log('🔍 DEBUG MultiTransfer - Status reçu: ${transactionResult.status}');
        log('🔍 DEBUG MultiTransfer - TransactionId: ${transactionResult.transactionId}');

        if (transactionResult.status == TransactionStatus.succeeded) {
          _updateRecipientSuccess(recipient, transactionResult.transactionId);
        } else {
          _updateRecipientFailure(
            recipient,
            transactionResult.errorMessage ??
                'Transfer échoué - Status: ${transactionResult.status}',
          );
        }
      },
    );
  }

  /// Met à jour le statut d'un destinataire
  void _updateRecipientStatus(
    TransferRecipient recipient,
    TransferStatus status,
  ) {
    final updatedRecipients = List<TransferRecipient>.from(state.recipients);
    final index = updatedRecipients.indexWhere(
      (r) => r.phoneNumber == recipient.phoneNumber,
    );
    if (index != -1) {
      updatedRecipients[index] = recipient.copyWith(status: status);
      emit(
        MultiTransferProcessing(
          recipients: updatedRecipients,
          senderPhoneNumber: state.senderPhoneNumber,
          providerCode: state.providerCode,
        ),
      );
    }
  }

  /// Met à jour un destinataire en cas de succès
  void _updateRecipientSuccess(
    TransferRecipient recipient,
    String transactionId,
  ) {
    final updatedRecipients = List<TransferRecipient>.from(state.recipients);
    final index = updatedRecipients.indexWhere(
      (r) => r.phoneNumber == recipient.phoneNumber,
    );
    if (index != -1) {
      updatedRecipients[index] = recipient.copyWith(
        status: TransferStatus.success,
        transactionId: transactionId,
      );
      emit(
        MultiTransferProcessing(
          recipients: updatedRecipients,
          senderPhoneNumber: state.senderPhoneNumber,
          providerCode: state.providerCode,
        ),
      );
    }
  }

  /// Met à jour un destinataire en cas d'échec
  void _updateRecipientFailure(
    TransferRecipient recipient,
    String errorMessage,
  ) {
    final updatedRecipients = List<TransferRecipient>.from(state.recipients);
    final index = updatedRecipients.indexWhere(
      (r) => r.phoneNumber == recipient.phoneNumber,
    );
    if (index != -1) {
      updatedRecipients[index] = recipient.copyWith(
        status: TransferStatus.failed,
        errorMessage: errorMessage,
      );
      emit(
        MultiTransferProcessing(
          recipients: updatedRecipients,
          senderPhoneNumber: state.senderPhoneNumber,
          providerCode: state.providerCode,
        ),
      );
    }
  }

  /// Construit le résultat final
  MultiTransferResult _buildResult() {
    final recipients = state.recipients;
    final hasAllSucceeded = recipients.every(
      (r) => r.status == TransferStatus.success,
    );
    final hasAllFailed = recipients.every(
      (r) => r.status == TransferStatus.failed,
    );
    final hasAnyFailure = recipients.any(
      (r) => r.status == TransferStatus.failed,
    );

    TransactionStatus overallStatus;
    String? errorMessage;

    if (hasAllSucceeded) {
      overallStatus = TransactionStatus.succeeded;
    } else if (hasAllFailed) {
      overallStatus = TransactionStatus.failed;
      errorMessage = 'Tous les transferts ont échoué';
    } else if (hasAnyFailure) {
      // Cas partiel : certains ont réussi, d'autres ont échoué
      overallStatus = TransactionStatus.failed;
      final failedCount = recipients
          .where((r) => r.status == TransferStatus.failed)
          .length;
      final successCount = recipients
          .where((r) => r.status == TransferStatus.success)
          .length;
      errorMessage =
          '$failedCount transfert(s) échoué(s) sur ${recipients.length} ($successCount réussi(s))';
    } else {
      overallStatus = TransactionStatus.succeeded;
    }

    return MultiTransferResult(
      recipients: List.from(recipients),
      status: overallStatus,
      errorMessage: errorMessage,
    );
  }
}
