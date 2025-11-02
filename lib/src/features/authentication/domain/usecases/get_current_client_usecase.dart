import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';
import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/features/authentication/domain/repositories/auth_repository.dart';

/// UseCase pour récupérer le client actuel
///
/// Récupère les informations du client connecté depuis le cache local
class GetCurrentClientUseCase {
  final AuthRepository _repository;

  GetCurrentClientUseCase(this._repository);

  /// Récupère le client actuellement connecté
  ///
  /// Retourne un [Client] si un utilisateur est connecté
  /// Lance une [AuthFailure] si aucun client n'est trouvé
  ResultFuture<Client> call() {
    return _repository.getCurrentClient();
  }
}
