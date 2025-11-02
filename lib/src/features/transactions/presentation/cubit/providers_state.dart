part of 'providers_cubit.dart';

abstract class ProvidersState extends Equatable {
  const ProvidersState();

  @override
  List<Object?> get props => [];
}

class ProvidersInitial extends ProvidersState {}

class ProvidersLoading extends ProvidersState {}

class ProvidersLoaded extends ProvidersState {
  final List<ProviderMetadata> providers;

  const ProvidersLoaded(this.providers);

  @override
  List<Object?> get props => [providers];
}

class ProvidersError extends ProvidersState {
  final String message;

  const ProvidersError(this.message);

  @override
  List<Object?> get props => [message];
}
