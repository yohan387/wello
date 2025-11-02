import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';
import 'package:welloo_sdk/src/features/authentication/domain/repositories/auth_repository.dart';

/// UseCase pour vérifier si un utilisateur est enregistré
///
/// Vérifie la présence d'un utilisateur connecté dans le cache local
class CheckUserRegisteredUseCase {
  final AuthRepository _repository;

  CheckUserRegisteredUseCase(this._repository);

  /// Vérifie si un utilisateur est actuellement enregistré
  ///
  /// Retourne [true] si un utilisateur est enregistré, [false] sinon
  ResultFuture<bool> call() {
    return _repository.isUserRegistered();
  }
}
