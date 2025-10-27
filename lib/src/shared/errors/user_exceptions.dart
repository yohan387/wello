/// Exception thrown when user tries to perform an action without being registered
class UserNotRegisteredException implements Exception {
  final String message;

  UserNotRegisteredException([
    this.message = 'User not registered. Please call registerClient() first.',
  ]);

  @override
  String toString() => 'UserNotRegisteredException: $message';
}

/// Exception thrown when both access and refresh tokens are expired
class TokenExpiredException implements Exception {
  final String message;

  TokenExpiredException([
    this.message = 'Session expired. Please login again.',
  ]);

  @override
  String toString() => 'TokenExpiredException: $message';
}

/// Exception thrown when registration fails
class RegistrationFailedException implements Exception {
  final String message;

  RegistrationFailedException([
    this.message = 'Failed to register user. Please try again.',
  ]);

  @override
  String toString() => 'RegistrationFailedException: $message';
}
