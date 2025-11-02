import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transfer_recipient.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/multi_transfer_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/providers/services/_provider_service_interface.dart';

part 'multi_transfer_state.dart';

/// Cubit pour gérer les transferts multi-destinataires
///
/// Traite plusieurs transferts en parallèle et suit l'état de chacun
class MultiTransferCubit extends Cubit<MultiTransferState> {
  final List<TransferRecipient> _recipients;
  final IProviderService _providerService;
  final String _senderPhoneNumber;
  final String _providerCode;

  List<TransferRecipient> get recipients => _recipients;

  MultiTransferCubit({
    required List<TransferRecipient> recipients,
    required IProviderService providerService,
    required String senderPhoneNumber,
    required String providerCode,
  })  : _recipients = recipients,
        _providerService = providerService,
        _senderPhoneNumber = senderPhoneNumber,
        _providerCode = providerCode,
        super(MultiTransferInitial());

  /// Traite tous les transferts en parallèle
  Future<MultiTransferResult> processAllTransfers() async {
    log(
      'MultiTransferCubit: Starting ${_recipients.length} transfers in parallel',
    );

    // Émettre l'état initial de traitement
    emit(MultiTransferProcessing(List.from(_recipients)));

    // Capturer un snapshot de la liste pour éviter les problèmes de mutations
    final recipientsSnapshot = List<TransferRecipient>.from(_recipients);

    await Future.wait(
      recipientsSnapshot.map((recipient) => _processSingleTransfer(recipient)),
      eagerError: false,
    );

    log('MultiTransferCubit: All transfers completed');
    final result = _buildResult();
    emit(MultiTransferCompleted(result));
    return result;
  }

  /// Traite un transfert individuel
  Future<void> _processSingleTransfer(TransferRecipient recipient) async {
    // Passer si déjà réussi mais notifier l'UI quand même
    if (recipient.status == TransferStatus.success) {
      log(
        'MultiTransferCubit: Transfer to ${recipient.phoneNumber} already succeeded, skipping',
      );
      emit(MultiTransferProcessing(List.from(_recipients)));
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
        'MultiTransferCubit: Transfer to ${recipient.phoneNumber} échoué: $e',
      );
      _updateRecipientFailure(recipient, e.toString());
    }
  }

  /// Met à jour le statut d'un destinataire
  void _updateRecipientStatus(
    TransferRecipient recipient,
    TransferStatus status,
  ) {
    final index = _recipients.indexWhere(
      (r) => r.phoneNumber == recipient.phoneNumber,
    );
    if (index != -1) {
      _recipients[index] = recipient.copyWith(status: status);
      emit(MultiTransferProcessing(List.from(_recipients)));
      log(
        'MultiTransferCubit: Updated ${recipient.phoneNumber} to status: $status',
      );
    }
  }

  /// Met à jour un destinataire en cas de succès
  void _updateRecipientSuccess(
    TransferRecipient recipient,
    String transactionId,
  ) {
    final index = _recipients.indexWhere(
      (r) => r.phoneNumber == recipient.phoneNumber,
    );
    if (index != -1) {
      _recipients[index] = recipient.copyWith(
        status: TransferStatus.success,
        transactionId: transactionId,
      );
      log(
        'MultiTransferCubit: Transfer to ${recipient.phoneNumber} succeeded: $transactionId',
      );
      emit(MultiTransferProcessing(List.from(_recipients)));
    }
  }

  /// Met à jour un destinataire en cas d'échec
  void _updateRecipientFailure(
    TransferRecipient recipient,
    String errorMessage,
  ) {
    final index = _recipients.indexWhere(
      (r) => r.phoneNumber == recipient.phoneNumber,
    );
    if (index != -1) {
      _recipients[index] = recipient.copyWith(
        status: TransferStatus.failed,
        errorMessage: errorMessage,
      );
      log(
        'MultiTransferCubit: Transfer to ${recipient.phoneNumber} failed: $errorMessage',
      );
      emit(MultiTransferProcessing(List.from(_recipients)));
    }
  }

  /// Construit le résultat final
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
