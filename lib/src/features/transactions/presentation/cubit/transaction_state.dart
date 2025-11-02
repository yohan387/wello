part of 'transaction_cubit.dart';

/// États pour les flux de transaction
abstract class TransactionState extends Equatable {
  const TransactionState();

  @override
  List<Object?> get props => [];
}

/// État initial
class TransactionInitial extends TransactionState {}

/// Chargement des providers
class TransactionLoading extends TransactionState {}

/// Providers chargés avec succès
class TransactionProvidersLoaded extends TransactionState {
  final List<ProviderMetadata> providers;

  const TransactionProvidersLoaded(this.providers);

  @override
  List<Object?> get props => [providers];
}

/// Transaction en cours de traitement
class TransactionProcessing extends TransactionState {}

/// Transaction réussie
class TransactionSuccess extends TransactionState {
  final TransactionResult result;

  const TransactionSuccess(this.result);

  @override
  List<Object?> get props => [result];
}

/// Erreur lors de la transaction
class TransactionError extends TransactionState {
  final String message;

  const TransactionError(this.message);

  @override
  List<Object?> get props => [message];
}
