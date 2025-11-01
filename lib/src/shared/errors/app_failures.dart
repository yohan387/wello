import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';

abstract class Failure extends Equatable {
  final String userMessage;

  const Failure(this.userMessage);

  @override
  List<Object?> get props => [userMessage];
}

class ServerFailure extends Failure {
  const ServerFailure([
    super.userMessage = "Erreur serveur. Veuillez réessayer ultérieurement.",
  ]);

  factory ServerFailure.fromException(ServerException exception) {
    return const ServerFailure();
  }
}

class CacheFailure extends Failure {
  const CacheFailure([
    super.userMessage =
        "Erreur de stockage local. Veuillez réessayer ou réinstaller l'application.",
  ]);

  factory CacheFailure.fromException(CacheException exception) {
    return const CacheFailure();
  }
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.userMessage =
        "Problème de connexion. Vérifiez votre connexion internet.",
  ]);

  factory NetworkFailure.fromException(NetworkException exception) {
    return const NetworkFailure();
  }
}

class ApiFailure extends Failure {
  const ApiFailure([
    super.userMessage = "Erreur de communication. Veuillez réessayer.",
  ]);

  factory ApiFailure.fromException(ApiClientException exception) {
    return const ApiFailure();
  }
}

class AuthFailure extends Failure {
  const AuthFailure([
    super.userMessage = "Erreur d'authentification. Veuillez vous reconnecter.",
  ]);

  factory AuthFailure.fromException(AuthenticationException exception) {
    return const AuthFailure();
  }
}

class ValidationFailure extends Failure {
  const ValidationFailure([
    super.userMessage =
        "Données invalides. Veuillez vérifier vos informations.",
  ]);

  factory ValidationFailure.fromException(ValidationException exception) {
    return const ValidationFailure();
  }
}

class UnknownFailure extends Failure {
  const UnknownFailure([
    super.userMessage = "Une erreur inattendue s'est produite.",
  ]);

  factory UnknownFailure.fromException(dynamic exception) {
    return const UnknownFailure();
  }
}
