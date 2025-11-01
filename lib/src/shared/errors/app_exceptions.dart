abstract class AppException implements Exception {
  final String message;
  final dynamic error;
  final StackTrace? stackTrace;
  final String context;

  const AppException({
    required this.message,
    this.error,
    this.stackTrace,
    required this.context,
  });

  @override
  String toString() => '$runtimeType: $message (context: $context)';
}

class ServerException extends AppException {
  const ServerException({
    super.message = "Erreur serveur",
    super.error,
    super.stackTrace,
    required super.context,
  });
}

class CacheException extends AppException {
  const CacheException({
    super.message = "Erreur de cache local",
    super.error,
    super.stackTrace,
    required super.context,
  });
}

class NetworkException extends AppException {
  const NetworkException({
    super.message = "Erreur de connexion réseau",
    super.error,
    super.stackTrace,
    required super.context,
  });
}

class ApiClientException extends AppException {
  const ApiClientException({
    super.message = "Erreur API",
    super.error,
    super.stackTrace,
    required super.context,
  });
}

class AuthenticationException extends AppException {
  const AuthenticationException({
    super.message = "Erreur d'authentification",
    super.error,
    super.stackTrace,
    required super.context,
  });
}

class ValidationException extends AppException {
  const ValidationException({
    super.message = "Erreur de validation",
    super.error,
    super.stackTrace,
    required super.context,
  });
}

class UnknownException extends AppException {
  const UnknownException({
    super.message = "Erreur inconnue",
    super.error,
    super.stackTrace,
    required super.context,
  });
}
