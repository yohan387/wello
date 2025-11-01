import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';

part 'internal_exceptions.dart';
part 'failures.dart';

abstract class AppBaseError extends Equatable {
  final int statusCode;
  final String message;
  final String description;

  const AppBaseError({
    required this.statusCode,
    required this.message,
    required this.description,
  });

  @override
  List<Object?> get props => [statusCode, message, description];
}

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
