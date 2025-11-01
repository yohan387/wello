import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/shared/network/api_response.dart';
import 'package:welloo_sdk/src/shared/network/http_error_mapper.dart';
import 'package:welloo_sdk/src/shared/services/connectivity_service.dart';

/// Client HTTP centralisé avec gestion automatique des erreurs
///
/// Ce client enveloppe tous les appels API et gère automatiquement :
/// - La vérification de la connexion Internet
/// - Les timeouts
/// - Les erreurs HTTP (4xx, 5xx)
/// - Le parsing JSON
/// - Les exceptions réseau
/// - Le logging
class ApiClient {
  final http.Client _httpClient;
  final IConnectivityService _connectivityService;
  final Duration defaultTimeout;
  final bool enableLogging;

  ApiClient({
    required http.Client httpClient,
    required IConnectivityService connectivityService,
    this.defaultTimeout = const Duration(minutes: 2),
    this.enableLogging = true,
  }) : _httpClient = httpClient,
       _connectivityService = connectivityService;

  /// Effectue une requête POST avec gestion automatique des erreurs
  ///
  /// [url] : URL complète de l'endpoint
  /// [headers] : Headers HTTP (Content-Type ajouté automatiquement si absent)
  /// [body] : Corps de la requête (sera encodé en JSON)
  /// [timeout] : Timeout personnalisé (utilise defaultTimeout si null)
  /// [context] : Contexte pour les messages d'erreur (ex: "deposit", "transfer")
  ///
  /// Returns [ApiResponse] en cas de succès (2xx)
  /// Throws [ServerException] en cas d'erreur
  Future<ApiResponse> post({
    required String url,
    required Map<String, String> headers,
    required Map<String, dynamic> body,
    Duration? timeout,
    String? context,
  }) async {
    return _executeRequest(
      method: 'POST',
      url: url,
      headers: headers,
      body: body,
      timeout: timeout,
      context: context,
    );
  }

  /// Effectue une requête GET avec gestion automatique des erreurs
  Future<ApiResponse> get({
    required String url,
    required Map<String, String> headers,
    Duration? timeout,
    String? context,
  }) async {
    return _executeRequest(
      method: 'GET',
      url: url,
      headers: headers,
      timeout: timeout,
      context: context,
    );
  }

  /// Effectue une requête PUT avec gestion automatique des erreurs
  Future<ApiResponse> put({
    required String url,
    required Map<String, String> headers,
    required Map<String, dynamic> body,
    Duration? timeout,
    String? context,
  }) async {
    return _executeRequest(
      method: 'PUT',
      url: url,
      headers: headers,
      body: body,
      timeout: timeout,
      context: context,
    );
  }

  /// Effectue une requête DELETE avec gestion automatique des erreurs
  Future<ApiResponse> delete({
    required String url,
    required Map<String, String> headers,
    Duration? timeout,
    String? context,
  }) async {
    return _executeRequest(
      method: 'DELETE',
      url: url,
      headers: headers,
      timeout: timeout,
      context: context,
    );
  }

  /// Exécute la requête HTTP avec gestion centralisée des erreurs
  Future<ApiResponse> _executeRequest({
    required String method,
    required String url,
    required Map<String, String> headers,
    Map<String, dynamic>? body,
    Duration? timeout,
    String? context,
  }) async {
    final effectiveTimeout = timeout ?? defaultTimeout;
    final uri = Uri.parse(url);

    // Ajoute Content-Type si absent
    final effectiveHeaders = Map<String, String>.from(headers);
    if (body != null && !effectiveHeaders.containsKey('Content-Type')) {
      effectiveHeaders['Content-Type'] = 'application/json';
    }

    if (enableLogging) {
      log('ApiClient [$method] $url');
      if (body != null) {
        log('ApiClient [Body] ${json.encode(body)}');
      }
    }

    try {
      // Vérification de la connexion Internet AVANT l'appel
      await _ensureConnected(context);

      // Exécute la requête HTTP
      final response =
          await _performRequest(
            method: method,
            uri: uri,
            headers: effectiveHeaders,
            body: body,
          ).timeout(
            effectiveTimeout,
            onTimeout: () {
              throw ServerException(
                message: 'Délai d\'attente dépassé',
                error:
                    'La requête ${context ?? method} a pris trop de temps (>${effectiveTimeout.inSeconds}s)',
                context: 'Problème de timeout dans ApiClient',
              );
            },
          );

      if (enableLogging) {
        log('ApiClient [Response] ${response.statusCode}');
      }

      // Gère la réponse
      return _handleResponse(response, context: context);
    } on ServerException {
      // Re-throw les ServerException déjà formattées
      rethrow;
    } on TimeoutException catch (e) {
      if (enableLogging) {
        log('ApiClient [Timeout] $e');
      }
      throw ServerException(
        message: 'Délai d\'attente dépassé',
        error: 'La requête ${context ?? method} a expiré',
        context: 'Problème de timeout dans ApiClient',
      );
    } on SocketException catch (e) {
      if (enableLogging) {
        log('ApiClient [SocketException] $e');
      }
      throw NoConnectionException();
    } on http.ClientException catch (e) {
      if (enableLogging) {
        log('ApiClient [ClientException] $e');
      }
      // Vérifier si c'est une erreur de résolution DNS (pas de connexion)
      if (e.message.contains('Failed host lookup') ||
          e.message.contains('No address associated')) {
        throw NoConnectionException();
      }
      throw ServerException(
        message: 'Erreur de connexion',
        error: 'Impossible de se connecter au serveur: ${e.message}',
        context: 'Problème de connexion dans ApiClient',
      );
    } on FormatException catch (e) {
      if (enableLogging) {
        log('ApiClient [FormatException] $e');
      }
      throw ServerException(
        message: 'Réponse invalide du serveur',
        error: 'Impossible de décoder la réponse JSON: ${e.message}',
        context: 'Problème de format dans ApiClient',
      );
    } catch (e) {
      if (enableLogging) {
        log('ApiClient [UnexpectedException] $e');
      }
      throw ServerException(
        message: 'Erreur inattendue',
        error: e.toString(),
        context: 'Problème inattendu dans ApiClient',
      );
    }
  }

  /// Effectue la requête HTTP selon la méthode
  Future<http.Response> _performRequest({
    required String method,
    required Uri uri,
    required Map<String, String> headers,
    Map<String, dynamic>? body,
  }) {
    final encodedBody = body != null ? json.encode(body) : null;

    switch (method.toUpperCase()) {
      case 'GET':
        return _httpClient.get(uri, headers: headers);
      case 'POST':
        return _httpClient.post(uri, headers: headers, body: encodedBody);
      case 'PUT':
        return _httpClient.put(uri, headers: headers, body: encodedBody);
      case 'DELETE':
        return _httpClient.delete(uri, headers: headers);
      default:
        throw ArgumentError('Méthode HTTP non supportée: $method');
    }
  }

  /// Gère la réponse HTTP et la transforme en ApiResponse ou ServerException
  ApiResponse _handleResponse(http.Response response, {String? context}) {
    // Succès (2xx)
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        // Parse le JSON
        final decodedData = response.body.isEmpty
            ? <String, dynamic>{}
            : json.decode(utf8.decode(response.bodyBytes))
                  as Map<String, dynamic>;

        return ApiResponse.fromHttpResponse(response, decodedData);
      } on FormatException catch (e) {
        throw ServerException(
          message: 'Erreur de format',
          error: 'Impossible de parser la réponse JSON: ${e.message}',
          context: 'Problème de format dans ApiClient',
        );
      }
    }

    // Erreur (4xx, 5xx, etc.)
    throw HttpErrorMapper.mapHttpError(response, context: context);
  }

  /// Vérifie qu'il y a une connexion Internet avant de faire l'appel
  Future<void> _ensureConnected(String? context) async {
    final hasConnection = await _connectivityService.hasConnection();

    if (!hasConnection) {
      if (enableLogging) {
        log(
          'ApiClient [NoConnection] ${context ?? "Request"} aborted - no internet connection',
        );
      }
      throw NoConnectionException(context: context);
    }
  }

  /// Ferme le client HTTP
  void close() {
    _httpClient.close();
  }
}

/// Exception lancée quand il n'y a pas de connexion Internet
class NoConnectionException extends ServerException {
  const NoConnectionException({String? context})
    : super(
        message: 'Pas de connexion Internet',
        error: context != null
            ? 'Impossible d\'effectuer $context : vérifiez votre connexion Internet'
            : 'Veuillez vérifier votre connexion Internet et réessayer',
        context: context ?? 'NoConnectionException',
      );
}
