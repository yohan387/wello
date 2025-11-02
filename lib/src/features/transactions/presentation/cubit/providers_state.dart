part of 'providers_cubit.dart';

/// États pour le chargement des providers
abstract class ProvidersState extends Equatable {
  const ProvidersState();

  @override
  List<Object?> get props => [];
}

/// État initial
class ProvidersInitial extends ProvidersState {}

/// Chargement des providers
class ProvidersLoading extends ProvidersState {}

/// Providers chargés avec succès
class ProvidersLoaded extends ProvidersState {
  final List<ProviderMetadata> providers;

  const ProvidersLoaded(this.providers);

  @override
  List<Object?> get props => [providers];
}

/// Erreur lors du chargement des providers
class ProvidersError extends ProvidersState {
  final String message;

  const ProvidersError(this.message);

  @override
  List<Object?> get props => [message];
}
