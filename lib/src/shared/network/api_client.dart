import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/shared/network/api_response.dart';
import 'package:welloo_sdk/src/shared/network/http_error_mapper.dart';
import 'package:welloo_sdk/src/shared/data/i_auth_token_service.dart';

/// Client HTTP centralisé avec gestion automatique des erreurs et authentification
///
/// Ce client enveloppe tous les appels API et gère automatiquement :
/// - Les timeouts
/// - Les erreurs HTTP (4xx, 5xx)
/// - Le parsing JSON
/// - Les exceptions réseau
/// - Le logging
/// - L'authentification automatique avec refresh token (si tokenService fourni)
///
/// Note: La vérification de connexion Internet est gérée au niveau
/// des repositories via BaseRepositoryMixin pour plus de flexibilité.
class ApiClient {
  final http.Client _httpClient;
  final Duration defaultTimeout;
  final bool enableLogging;
  final IAuthTokenService? _tokenService;

  ApiClient({
    required http.Client httpClient,
    this.defaultTimeout = const Duration(minutes: 2),
    this.enableLogging = true,
    IAuthTokenService? tokenService,
  }) : _httpClient = httpClient,
       _tokenService = tokenService;

  /// Effectue une requête POST avec gestion automatique des erreurs
  ///
  /// [url] : URL complète de l'endpoint
  /// [headers] : Headers HTTP (Content-Type ajouté automatiquement si absent)
  /// [body] : Corps de la requête (sera encodé en JSON)
  /// [timeout] : Timeout personnalisé (utilise defaultTimeout si null)
  /// [context] : Contexte pour les messages d'erreur (ex: "deposit", "transfer")
  /// [authenticated] : Si true et tokenService fourni, ajoute automatiquement le Bearer token
  ///
  /// Returns [ApiResponse] en cas de succès (2xx)
  /// Throws [ServerException] en cas d'erreur
  Future<ApiResponse> post({
    required String url,
    required Map<String, String> headers,
    required Map<String, dynamic> body,
    Duration? timeout,
    String? context,
    bool authenticated = false,
  }) async {
    if (authenticated && _tokenService != null) {
      return _executeWithRetry(
        (token) => _executeRequest(
          method: 'POST',
          url: url,
          headers: {...headers, 'Authorization': 'Bearer $token'},
          body: body,
          timeout: timeout,
          context: context,
        ),
        context ?? 'POST',
      );
    }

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
    bool authenticated = false,
  }) async {
    if (authenticated && _tokenService != null) {
      return _executeWithRetry(
        (token) => _executeRequest(
          method: 'GET',
          url: url,
          headers: {...headers, 'Authorization': 'Bearer $token'},
          timeout: timeout,
          context: context,
        ),
        context ?? 'GET',
      );
    }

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
    bool authenticated = false,
  }) async {
    if (authenticated && _tokenService != null) {
      return _executeWithRetry(
        (token) => _executeRequest(
          method: 'PUT',
          url: url,
          headers: {...headers, 'Authorization': 'Bearer $token'},
          body: body,
          timeout: timeout,
          context: context,
        ),
        context ?? 'PUT',
      );
    }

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
    bool authenticated = false,
  }) async {
    if (authenticated && _tokenService != null) {
      return _executeWithRetry(
        (token) => _executeRequest(
          method: 'DELETE',
          url: url,
          headers: {...headers, 'Authorization': 'Bearer $token'},
          timeout: timeout,
          context: context,
        ),
        context ?? 'DELETE',
      );
    }

    return _executeRequest(
      method: 'DELETE',
      url: url,
      headers: headers,
      timeout: timeout,
      context: context,
    );
  }

  /// Exécute une requête avec gestion automatique du refresh token
  Future<ApiResponse> _executeWithRetry(
    Future<ApiResponse> Function(String token) request,
    String context,
  ) async {
    final token = await _tokenService!.getAccessToken();

    try {
      return await request(token);
    } on ServerException catch (e) {
      final isAuthError =
          e.message.toLowerCase().contains('401') ||
          e.message.toLowerCase().contains('403') ||
          e.message.toLowerCase().contains('non autorisé') ||
          e.message.toLowerCase().contains('unauthorized') ||
          e.message.toLowerCase().contains('accès non autorisé');

      if (isAuthError) {
        final refreshed = await _tokenService.refreshTokens();

        if (refreshed) {
          final newToken = await _tokenService.getAccessToken();
          return await request(newToken);
        } else {
          throw const AuthenticationException(
            message: 'Session expirée. Veuillez vous reconnecter',
            context: 'ApiClient.tokenRefreshFailed',
          );
        }
      }

      rethrow;
    }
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

    final effectiveHeaders = Map<String, String>.from(headers);
    if (body != null && !effectiveHeaders.containsKey('Content-Type')) {
      effectiveHeaders['Content-Type'] = 'application/json';
    }

    if (enableLogging) {
      if (body != null) {}
    }

    try {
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

      if (enableLogging) {}

      return _handleResponse(response, context: context);
    } on ServerException {
      rethrow;
    } on TimeoutException {
      if (enableLogging) {}
      throw ServerException(
        message: 'Délai d\'attente dépassé',
        error: 'La requête ${context ?? method} a expiré',
        context: 'Problème de timeout dans ApiClient',
      );
    } on SocketException {
      if (enableLogging) {}
      throw NoConnectionException();
    } on http.ClientException catch (e) {
      if (enableLogging) {}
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
      if (enableLogging) {}
      throw ServerException(
        message: 'Réponse invalide du serveur',
        error: 'Impossible de décoder la réponse JSON: ${e.message}',
        context: 'Problème de format dans ApiClient',
      );
    } catch (e) {
      if (enableLogging) {}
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
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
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

    throw HttpErrorMapper.mapHttpError(response, context: context);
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
