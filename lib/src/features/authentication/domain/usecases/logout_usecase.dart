import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';
import 'package:welloo_sdk/src/features/authentication/domain/repositories/auth_repository.dart';

/// UseCase pour la déconnexion
///
/// Gère la déconnexion de l'utilisateur en nettoyant les tokens et données locales
class LogoutUseCase {
  final AuthRepository _repository;

  LogoutUseCase(this._repository);

  /// Déconnecte l'utilisateur actuel
  ///
  /// Efface les tokens et les données client du stockage local
  ResultVoid call() {
    return _repository.logout();
  }
}
