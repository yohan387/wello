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

    emit(MultiTransferProcessing(List.from(_recipients)));

    final recipientsSnapshot = List<TransferRecipient>.from(_recipients);

    await Future.wait(
      recipientsSnapshot.map((recipient) => _processSingleTransfer(recipient)),
      eagerError: false,
    );

    final result = _buildResult();
    emit(MultiTransferCompleted(result));
    return result;
  }

  /// Traite un transfert individuel
  Future<void> _processSingleTransfer(TransferRecipient recipient) async {
    if (recipient.status == TransferStatus.success) {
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

      // TODO: Logging temporaire pour debug
      print('🔍 DEBUG MultiTransfer - Recipient: ${recipient.displayName}');
      print('🔍 DEBUG MultiTransfer - Status reçu: ${result.status}');
      print('🔍 DEBUG MultiTransfer - TransactionId: ${result.transactionId}');
      print('🔍 DEBUG MultiTransfer - ErrorMessage: ${result.errorMessage}');

      if (result.status == TransactionStatus.succeeded) {
        _updateRecipientSuccess(recipient, result.transactionId);
      } else {
        _updateRecipientFailure(
          recipient,
          result.errorMessage ?? 'Transfer échoué - Status: ${result.status}',
        );
      }
    } catch (e) {
      print('🔍 DEBUG MultiTransfer - Exception: $e');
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
    final hasAnyFailure = _recipients.any(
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
      final failedCount = _recipients.where((r) => r.status == TransferStatus.failed).length;
      final successCount = _recipients.where((r) => r.status == TransferStatus.success).length;
      errorMessage = '$failedCount transfert(s) échoué(s) sur ${_recipients.length} ($successCount réussi(s))';
    } else {
      overallStatus = TransactionStatus.succeeded;
    }

    return MultiTransferResult(
      recipients: List.from(_recipients),
      status: overallStatus,
      errorMessage: errorMessage,
    );
  }
}
