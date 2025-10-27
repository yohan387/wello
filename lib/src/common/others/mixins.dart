import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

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

mixin ApiMixin {
  final http.Client _client = http.Client();

  Future<T> sendRequest<T>({
    required ApiMethod method,
    required String url,
    Map<String, dynamic>? body,
    String? token,
    required T Function(Uint8List) responseHandler,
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
          response = await _client
              .post(requestUrl, headers: headers, body: jsonEncode(body))
              .timeout(timeoutDuration);

        case ApiMethod.get:
          response = await _client
              .get(requestUrl, headers: headers)
              .timeout(timeoutDuration);

        case ApiMethod.put:
          response = await _client
              .put(requestUrl, headers: headers, body: jsonEncode(body))
              .timeout(timeoutDuration);

        case ApiMethod.delete:
          response = await _client
              .delete(requestUrl, headers: headers, body: jsonEncode(body))
              .timeout(timeoutDuration);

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
        throw ApiException(
          statusCode: AppErrorStatusCode.api,
          message: "Délai d'attente expiré.",
          description: e.toString(),

          howToResolveError: "Veuillez réessayer ultérieurement.",
        );
      } else if (e is ApiException) {
        rethrow;
      } else if (e is SocketException) {
        throw ApiException(
          statusCode: AppErrorStatusCode.socket,
          message: "La communication avec le serveur a échoué.",
          description: e.toString(),
        );
      } else {
        throw InternalAppException(description: e.toString());
      }
    }
  }
}
