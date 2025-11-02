part of 'multi_transfer_cubit.dart';

/// États pour les transferts multi-destinataires
abstract class MultiTransferState extends Equatable {
  const MultiTransferState();

  @override
  List<Object?> get props => [];
}

/// État initial
class MultiTransferInitial extends MultiTransferState {}

/// Traitement des transferts en cours
class MultiTransferProcessing extends MultiTransferState {
  final List<TransferRecipient> recipients;

  const MultiTransferProcessing(this.recipients);

  @override
  List<Object?> get props => [recipients];
}

/// Tous les transferts sont terminés (succès ou échec)
class MultiTransferCompleted extends MultiTransferState {
  final MultiTransferResult result;

  const MultiTransferCompleted(this.result);

  @override
  List<Object?> get props => [result];
}
