part of 'error.dart';

// Exception used for internal errors within the app
abstract class BaseException extends AppBaseError implements Exception {
  final String howToResolveError;
  const BaseException({
    required super.statusCode,
    required super.message,
    required super.description,
    required this.howToResolveError,
  });
}

class ApiException extends BaseException {
  const ApiException({
    super.statusCode = AppErrorStatusCode.api,
    required super.message,
    required super.description,
    super.howToResolveError = "Veuillez réessayer ultérieurement.",
  });
}

class AppLocalStorageException extends BaseException {
  const AppLocalStorageException({
    super.statusCode = AppErrorStatusCode.localStorage,
    required super.message,
    required super.description,
    super.howToResolveError =
        "Veuillez fermer l'application puis réessayer. Si après plusieurs tentatives le problème persiste, nous vous prions de désinstaller puis réinstaller l'appli.",
  });
}

class NetworkExeption extends BaseException {
  const NetworkExeption({
    super.statusCode = AppErrorStatusCode.network,
    super.message = "Problème réseau.",
    super.description = "Problème de connexion internet.",
    super.howToResolveError =
        "Vérifiez que votre connexion à internet est activée puis réessayez.",
  });
}

class InternalAppException extends BaseException {
  const InternalAppException({
    super.statusCode = AppErrorStatusCode.internal,
    super.message = "Un problème interne est survenu.",
    required super.description,
    super.howToResolveError = "Veuillez réessayer ultérieurement.",
  });
}
