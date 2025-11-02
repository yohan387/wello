import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/features/authentication/domain/usecases/register_client_usecase.dart';
import 'package:welloo_sdk/src/features/authentication/domain/usecases/logout_usecase.dart';
import 'package:welloo_sdk/src/features/authentication/domain/usecases/get_current_client_usecase.dart';
import 'package:welloo_sdk/src/features/authentication/domain/usecases/check_user_registered_usecase.dart';

part 'auth_state.dart';

/// Cubit pour gérer l'état de l'authentification
///
/// Gère l'enregistrement, la déconnexion et la vérification du statut d'authentification
class AuthCubit extends Cubit<AuthState> {
  final RegisterClientUseCase _registerClient;
  final LogoutUseCase _logout;
  final GetCurrentClientUseCase _getCurrentClient;
  final CheckUserRegisteredUseCase _checkUserRegistered;

  AuthCubit({
    required RegisterClientUseCase registerClient,
    required LogoutUseCase logout,
    required GetCurrentClientUseCase getCurrentClient,
    required CheckUserRegisteredUseCase checkUserRegistered,
  })  : _registerClient = registerClient,
        _logout = logout,
        _getCurrentClient = getCurrentClient,
        _checkUserRegistered = checkUserRegistered,
        super(AuthInitial());

  /// Vérifie si un utilisateur est déjà connecté
  ///
  /// Appelé au démarrage de l'application pour restaurer la session
  Future<void> checkAuthStatus() async {
    emit(AuthChecking());

    final result = await _checkUserRegistered();

    result.fold(
      (failure) => emit(Unauthenticated()),
      (isRegistered) async {
        if (isRegistered) {
          // Récupérer les informations du client
          final clientResult = await _getCurrentClient();
          clientResult.fold(
            (failure) => emit(Unauthenticated()),
            (client) => emit(Authenticated(client)),
          );
        } else {
          emit(Unauthenticated());
        }
      },
    );
  }

  /// Enregistre un nouveau client avec les tokens OAuth
  ///
  /// [accessToken] Token d'accès OAuth
  /// [refreshToken] Token de rafraîchissement
  Future<void> registerClient({
    required String accessToken,
    required String refreshToken,
  }) async {
    emit(AuthRegistering());

    final result = await _registerClient(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    result.fold(
      (failure) => emit(AuthError(failure.userMessage)),
      (client) => emit(Authenticated(client)),
    );
  }

  /// Déconnecte l'utilisateur actuel
  ///
  /// Efface les tokens et les données locales
  Future<void> logout() async {
    emit(AuthLoggingOut());

    final result = await _logout();

    result.fold(
      (failure) => emit(AuthError(failure.userMessage)),
      (_) => emit(Unauthenticated()),
    );
  }

  /// Rafraîchit les informations du client connecté
  ///
  /// Utile après une mise à jour du profil ou du wallet
  Future<void> refreshCurrentClient() async {
    final result = await _getCurrentClient();

    result.fold(
      (failure) {
        // Si le client n'est plus trouvé, déconnecter
        emit(Unauthenticated());
      },
      (client) => emit(Authenticated(client)),
    );
  }

  /// Réinitialise l'état à initial
  void reset() {
    emit(AuthInitial());
  }
}
