part of 'transaction_processing_cubit.dart';

abstract class TransactionProcessingState extends Equatable {
  const TransactionProcessingState();

  @override
  List<Object?> get props => [];
}

class ProcessingInitial extends TransactionProcessingState {}

class Processing extends TransactionProcessingState {}

class ProcessingSuccess extends TransactionProcessingState {
  final TransactionResult result;

  const ProcessingSuccess(this.result);

  @override
  List<Object?> get props => [result];
}

class ProcessingError extends TransactionProcessingState {
  final String message;

  const ProcessingError(this.message);

  @override
  List<Object?> get props => [message];
}
