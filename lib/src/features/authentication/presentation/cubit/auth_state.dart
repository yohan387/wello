part of 'auth_cubit.dart';

/// États de l'authentification
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// État initial - statut d'authentification inconnu
class AuthInitial extends AuthState {}

/// Vérification du statut d'authentification en cours
class AuthChecking extends AuthState {}

/// Utilisateur authentifié
class Authenticated extends AuthState {
  final Client client;

  const Authenticated(this.client);

  @override
  List<Object?> get props => [client];
}

/// Utilisateur non authentifié
class Unauthenticated extends AuthState {}

/// Enregistrement en cours
class AuthRegistering extends AuthState {}

/// Déconnexion en cours
class AuthLoggingOut extends AuthState {}

/// Erreur d'authentification
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
