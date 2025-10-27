import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/common/constants/constants.dart';
import 'package:welloo_sdk/src/common/errors/error.dart';
import 'package:welloo_sdk/src/common/others/connection_checker.dart';
import 'package:welloo_sdk/src/common/others/enums.dart';
import 'package:welloo_sdk/src/common/others/typedefs.dart';

mixin BaseRepoMixin {
  static const int maxTransactionCheckingRetries = 10;
  FutureResult<T> _execute<T>({
    required Future<T> Function() action,
    IConnectionChecker? connectionChecker,
    bool checkConnection = false,
  }) async {
    try {
      if (checkConnection) {
        final isConnected = await connectionChecker!.isConnected;
        if (!isConnected) return const Left(NetworkFailure());
      }

      final result = await action();
      return Right(result);
    } catch (e) {
      if (kDebugMode) log(e.toString());

      if (e is ApiException) {
        return Left(ApiFailure.fromException(e));
      } else if (e is AppLocalStorageException) {
        return Left(LocalStorageFailure.fromException(e));
      } else {
        return const Left(InternalAppFailure());
      }
    }
  }

  FutureResult<T> executeWithFailureHandling<T>(Future<T> Function() action) {
    return _execute(action: action);
  }

  FutureResult<T> executeWithConnectionCheck<T>(
    IConnectionChecker connectionChecker,
    Future<T> Function() action,
  ) {
    return _execute(
      action: action,
      connectionChecker: connectionChecker,
      checkConnection: true,
    );
  }
}

/// Mixin for API calls - requires HTTP client to be injected
mixin ApiMixin {
  /// Override this getter to provide HTTP client
  http.Client get httpClient;

  Future<T> sendRequest<T>({
    required ApiMethod method,
    required String url,
    Map<String, dynamic>? body,
    String? token,
    required T Function(List<int>) responseHandler,
    Map<String, String>? additionnalHeaders,
    Duration timeoutDuration = const Duration(minutes: 2),
  }) async {
    try {
      final headers = {
        'Content-Type': 'application/json; charset=UTF-8',
        if (token != null) 'Authorization': 'Bearer $token',
        if (additionnalHeaders != null) ...additionnalHeaders,
      };
      final requestUrl = Uri.parse(url);

      late http.Response response;

      switch (method) {
        case ApiMethod.post:
          response = await httpClient
              .post(requestUrl, headers: headers, body: jsonEncode(body))
              .timeout(timeoutDuration);
          log('✓ POST $url → ${response.statusCode}');

        case ApiMethod.get:
          response = await httpClient
              .get(requestUrl, headers: headers)
              .timeout(timeoutDuration);
          log('✓ GET $url → ${response.statusCode}');

        case ApiMethod.put:
          response = await httpClient
              .put(requestUrl, headers: headers, body: jsonEncode(body))
              .timeout(timeoutDuration);
          log('✓ PUT $url → ${response.statusCode}');

        case ApiMethod.delete:
          response = await httpClient
              .delete(requestUrl, headers: headers, body: jsonEncode(body))
              .timeout(timeoutDuration);
          log('✓ DELETE $url → ${response.statusCode}');

        default:
          throw UnsupportedError('Méthode HTTP non prise en charge : $method');
      }

      if (response.statusCode == 200) {
        return responseHandler(response.bodyBytes);
      } else if (response.statusCode == 401) {
        throw ApiException(
          statusCode: AppErrorStatusCode.invalideToken,
          message: "Accès non autorisé.",
          description: response.body.toString(),
          howToResolveError:
              "Veuillez vous déconnecter et vous reconnecter à nouveau.",
        );
      } else {
        throw ApiException(
          message: "Serveur indisponible.",
          description: response.body.toString(),
        );
      }
    } on Exception catch (e) {
      if (e is TimeoutException) {
        log('✗ $method $url → TIMEOUT');
        throw ApiException(
          statusCode: AppErrorStatusCode.api,
          message: "Délai d'attente expiré.",
          description: e.toString(),
          howToResolveError: "Veuillez réessayer ultérieurement.",
        );
      } else if (e is ApiException) {
        rethrow;
      } else if (e is SocketException) {
        log('✗ $method $url → SOCKET ERROR');
        throw ApiException(
          statusCode: AppErrorStatusCode.socket,
          message: "La communication avec le serveur a échoué.",
          description: e.toString(),
        );
      } else {
        log('✗ $method $url → INTERNAL ERROR: $e');
        throw InternalAppException(description: e.toString());
      }
    }
  }
}
