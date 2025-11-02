import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:finapay_sdk/core/models/sdk_result.dart';

import 'package:finapay_sdk/src/core/constant.dart';
import 'package:finapay_sdk/src/core/errors/exceptions.dart';
import 'package:finapay_sdk/src/core/errors/failures.dart';
import 'package:finapay_sdk/src/core/service_locator.dart';
import 'package:finapay_sdk/src/core/typedefs.dart';
import 'package:finapay_sdk/src/core/utils/connection_checker.dart';
import 'package:finapay_sdk/src/data/datasources/remote/finapay_backend/auth_client_request.dart';
import 'package:finapay_sdk/src/data/models/api_transaction_response.dart';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

mixin PollingMixin {
  Future<ApiTransactionResponse> pollTransactionStatus({
    required Future<ApiTransactionResponse> Function() checkStatus,
    int maxRetries = 10,
    Duration delay = const Duration(seconds: 3),
  }) async {
    int retryCount = 0;

    while (retryCount <= maxRetries) {
      final response = await checkStatus();
      final status = response.status;

      if (status != TransactionStatus.pending) {
        return response;
      }

      // Si on atteint le dernier essai avec un statut toujours en attente
      if (retryCount == maxRetries) {
        return response.copyWith(
          status: TransactionStatus.pendingTimeout,
          sdkResult: SdkResult.pendingTimeout(
            response.sdkResult.reference ?? "Ref : Aucun",
          ),
        );
      }

      retryCount++;
      await Future.delayed(delay);
    }

    throw const ApiFailure(
      message: "Problème interne",
      description:
          "Vérification des résultats de transaction dans pollTransactionStatus",
      statusCode: AppErrorStatusCode.internal,
      howToResolveError: "Veuillez réessayer plus tard",
    );
  }
}

mixin BaseRepoMixin {
  static const int maxTransactionCheckingRetries = 10;
  ResultFuture<T> _execute<T>({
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

  ResultFuture<T> executeWithFailureHandling<T>(Future<T> Function() action) {
    return _execute(action: action);
  }

  ResultFuture<T> executeWithConnectionCheck<T>(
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
  final AuthClientRequest _authClient = sl<AuthClientRequest>();
  final http.Client _httpClient = sl<http.Client>();

  Future<T> _executeRemoteCall<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (e) {
      if (kDebugMode) log(e.toString());
      if (e is TimeoutException) {
        throw ApiException(
          statusCode: AppErrorStatusCode.api,
          message: "Délai d'attente expiré.",
          description: e.toString(),
          howToResolveError: "Veuillez réessayer ultérieurement.",
          sdkResult: SdkResult.failed("Délai d'attente expiré."),
        );
      } else if (e is AppLocalStorageException) {
        throw AppLocalStorageException(
          statusCode: e.statusCode,
          message: e.message,
          description: e.toString(),
          sdkResult: SdkResult.failed(e.message),
        );
      } else if (e is ApiException) {
        throw ApiException(
          statusCode: e.statusCode,
          message: e.message,
          description: e.toString(),
          howToResolveError: e.howToResolveError,
          sdkResult: SdkResult.failed(e.message),
        );
      } else if (e is SocketException) {
        throw ApiException(
          statusCode: AppErrorStatusCode.socket,
          message: "La communication avec le serveur a échoué.",
          description: e.toString(),
          sdkResult:
              SdkResult.failed("La communication avec le serveur a échoué."),
        );
      } else {
        throw InternalAppException(
          description: e.toString(),
        );
      }
    }
  }

  Future<T> sendRequest<T>({
    required ApiMethod method,
    required String url,
    Map<String, dynamic>? body,
    required T Function(Uint8List) responseHandler,
    Map<String, String>? additionnalHeaders,
    Duration timeoutDuration = const Duration(minutes: 10),
  }) async {
    return _executeRemoteCall(() async {
      final headers = {
        'Content-Type': 'application/json; charset=UTF-8',
        if (additionnalHeaders != null) ...additionnalHeaders
      };
      final requestUrl = Uri.parse(url);
      late http.Response response;

      switch (method) {
        case ApiMethod.post:
          response = await _authClient.sendRequest(
            (token) => _httpClient
                .post(requestUrl,
                    headers: {
                      ...headers,
                      'Authorization': 'Bearer $token',
                    },
                    body: jsonEncode(body))
                .timeout(timeoutDuration),
          );
          break;
        case ApiMethod.get:
          response = await _authClient.sendRequest(
            (token) => _httpClient.get(requestUrl, headers: {
              ...headers,
              'Authorization': 'Bearer $token',
            }).timeout(timeoutDuration),
          );
          log(response.body.toString());
          break;
        case ApiMethod.put:
          response = await _authClient.sendRequest(
            (token) => _httpClient
                .put(requestUrl,
                    headers: {
                      ...headers,
                      'Authorization': 'Bearer $token',
                    },
                    body: jsonEncode(body))
                .timeout(timeoutDuration),
          );
          break;
        case ApiMethod.delete:
          response = await _authClient.sendRequest(
            (token) => _httpClient
                .delete(requestUrl,
                    headers: {
                      ...headers,
                      'Authorization': 'Bearer $token',
                    },
                    body: jsonEncode(body))
                .timeout(timeoutDuration),
          );
          break;
        default:
          throw UnsupportedError(
            'Méthode HTTP non prise en charge : $method',
          );
      }
      log(response.body.toString());
      if (response.statusCode == 200 || response.statusCode == 201) {
        return responseHandler(response.bodyBytes);
      } else if (response.statusCode == 400 ||
          response.statusCode == 401 ||
          response.statusCode == 403) {
        throw ApiException(
          statusCode: AppErrorStatusCode.invalideToken,
          message: "Accès non autorisé.",
          description: response.body.toString(),
          howToResolveError:
              "Veuillez vous déconnecter et vous reconnecter à nouveau. Si le problème persiste, veuillez contacter le service client.",
          sdkResult: SdkResult.failed("Accès non autorisé."),
        );
      } else {
        throw ApiException(
          message: "Serveur indisponible.",
          description: response.body.toString(),
          sdkResult: SdkResult.failed("Serveur indisponible."),
        );
      }
    });
  }
}
