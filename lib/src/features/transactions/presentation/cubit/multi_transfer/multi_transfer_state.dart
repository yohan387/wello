part of 'multi_transfer_cubit.dart';

/// États pour les transferts multi-destinataires
abstract class MultiTransferState extends Equatable {
  final List<TransferRecipient> recipients;
  final String senderPhoneNumber;
  final String providerCode;

  const MultiTransferState({
    required this.recipients,
    required this.senderPhoneNumber,
    required this.providerCode,
  });

  @override
  List<Object?> get props => [recipients, senderPhoneNumber, providerCode];
}

/// État initial
class MultiTransferInitial extends MultiTransferState {
  const MultiTransferInitial({
    required super.recipients,
    required super.senderPhoneNumber,
    required super.providerCode,
  });
}

/// Traitement des transferts en cours
class MultiTransferProcessing extends MultiTransferState {
  const MultiTransferProcessing({
    required super.recipients,
    required super.senderPhoneNumber,
    required super.providerCode,
  });
}

/// Tous les transferts sont terminés (succès ou échec)
class MultiTransferCompleted extends MultiTransferState {
  final MultiTransferResult result;

  const MultiTransferCompleted({
    required super.recipients,
    required super.senderPhoneNumber,
    required super.providerCode,
    required this.result,
  });

  @override
  List<Object?> get props => [recipients, senderPhoneNumber, providerCode, result];
}
