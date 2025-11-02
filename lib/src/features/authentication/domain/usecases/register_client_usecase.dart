import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';
import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/features/authentication/domain/repositories/auth_repository.dart';

/// UseCase pour l'enregistrement d'un client
///
/// Gère l'enregistrement du client avec les tokens d'authentification
class RegisterClientUseCase {
  final AuthRepository _repository;

  RegisterClientUseCase(this._repository);

  /// Enregistre un client avec les tokens fournis
  ///
  /// [accessToken] Token d'accès OAuth
  /// [refreshToken] Token de rafraîchissement
  ///
  /// Retourne le [Client] enregistré en cas de succès
  ResultFuture<Client> call({
    required String accessToken,
    required String refreshToken,
  }) {
    return _repository.registerClient(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }
}
