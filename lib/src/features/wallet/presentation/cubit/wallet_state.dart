part of 'wallet_cubit.dart';

/// États du Wallet
abstract class WalletState extends Equatable {
  const WalletState();

  @override
  List<Object?> get props => [];
}

/// État initial
class WalletInitial extends WalletState {}

/// Chargement en cours
class WalletLoading extends WalletState {}

/// Wallet chargé avec succès
class WalletLoaded extends WalletState {
  final Wallet wallet;

  const WalletLoaded(this.wallet);

  @override
  List<Object?> get props => [wallet];
}

/// Erreur lors du chargement
class WalletError extends WalletState {
  final String message;

  const WalletError(this.message);

  @override
  List<Object?> get props => [message];
}
