part of 'error.dart';

abstract class Failure extends AppBaseError {
  final String howToResolveError;
  const Failure({
    required super.statusCode,
    required super.message,
    required super.description,
    required this.howToResolveError,
  });
}

class ApiFailure extends Failure {
  const ApiFailure({
    super.statusCode = AppErrorStatusCode.api,
    super.message = "Erreur API",
    super.description = "La communiquation avec le serveur a échoué.",
    required super.howToResolveError,
  });

  ApiFailure.fromException(ApiException exception)
    : this(
        statusCode: exception.statusCode,
        message: exception.message,
        description: exception.description,
        howToResolveError: exception.howToResolveError,
      );
}

class LocalStorageFailure extends Failure {
  const LocalStorageFailure({
    super.statusCode = AppErrorStatusCode.localStorage,
    super.message = "Erreur stockage local",
    super.description = "Impossible d'accéder au stockage local.",
    required super.howToResolveError,
  });

  LocalStorageFailure.fromException(AppLocalStorageException exception)
    : this(
        statusCode: exception.statusCode,
        message: exception.message,
        description: exception.description,
        howToResolveError: exception.howToResolveError,
      );
}

class InternalAppFailure extends Failure {
  const InternalAppFailure({
    super.statusCode = AppErrorStatusCode.internal,
    super.message = "Problème interne",
    super.description = "Erreur interne de l'application",
    super.howToResolveError = "Veuillez réessayer ultérieurement.",
  });

  InternalAppFailure.fromException(dynamic exception)
    : this(
        statusCode: AppErrorStatusCode.internal,
        message: "Problème interne. Veuillez réessayer.",
        description: exception.toString(),
        howToResolveError: exception.howToResolveError,
      );
}

class NetworkFailure extends Failure {
  const NetworkFailure({
    super.statusCode = AppErrorStatusCode.network,
    super.message = "Erreur reseau",
    super.description = "Problème de connexion à internet",
    super.howToResolveError =
        "Vérifiez que votre connexion à internet est activée puis réessayez.",
  });

  NetworkFailure.fromException(ApiException exception)
    : this(
        statusCode: exception.statusCode,
        message: exception.message,
        description: exception.description,
        howToResolveError: exception.howToResolveError,
      );
}

class ServerFailure extends Failure {
  const ServerFailure({
    super.statusCode = AppErrorStatusCode.api,
    super.message = "Erreur serveur",
    super.description = "Le serveur a rencontré une erreur",
    super.howToResolveError = "Veuillez réessayer ultérieurement.",
  });
}

class CacheFailure extends Failure {
  const CacheFailure({
    super.statusCode = AppErrorStatusCode.localStorage,
    super.message = "Erreur de stockage",
    super.description = "Erreur lors de l'accès au stockage local",
    super.howToResolveError = "Veuillez réessayer ou réinstaller l'application.",
  });
}

class AuthFailure extends Failure {
  const AuthFailure({
    super.statusCode = AppErrorStatusCode.invalideToken,
    super.message = "Erreur d'authentification",
    super.description = "Problème avec vos identifiants",
    super.howToResolveError = "Veuillez vous reconnecter.",
  });
}

class UnknownFailure extends Failure {
  const UnknownFailure({
    super.statusCode = AppErrorStatusCode.internal,
    super.message = "Erreur inconnue",
    super.description = "Une erreur inattendue s'est produite",
    super.howToResolveError = "Veuillez réessayer.",
  });
}
