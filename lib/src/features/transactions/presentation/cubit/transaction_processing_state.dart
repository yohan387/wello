part of 'transaction_processing_cubit.dart';

/// États pour le traitement des transactions
abstract class TransactionProcessingState extends Equatable {
  const TransactionProcessingState();

  @override
  List<Object?> get props => [];
}

/// État initial
class ProcessingInitial extends TransactionProcessingState {}

/// Transaction en cours de traitement
class Processing extends TransactionProcessingState {}

/// Transaction réussie
class ProcessingSuccess extends TransactionProcessingState {
  final TransactionResult result;

  const ProcessingSuccess(this.result);

  @override
  List<Object?> get props => [result];
}

/// Erreur lors du traitement de la transaction
class ProcessingError extends TransactionProcessingState {
  final String message;

  const ProcessingError(this.message);

  @override
  List<Object?> get props => [message];
}
