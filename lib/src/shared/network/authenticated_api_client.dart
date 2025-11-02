import 'package:welloo_sdk/src/shared/network/api_client.dart';
import 'package:welloo_sdk/src/shared/network/api_response.dart';
import 'package:welloo_sdk/src/shared/data/i_auth_token_service.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';

/// API Client with automatic token refresh on 401/403 responses
///
/// This client wraps ApiClient and automatically:
/// - Adds Authorization header with access token
/// - Detects 401/403 errors (expired token)
/// - Refreshes token via AuthTokenService
/// - Retries the original request with new token
class AuthenticatedApiClient {
  final ApiClient _apiClient;
  final IAuthTokenService _tokenService;

  AuthenticatedApiClient({
    required ApiClient apiClient,
    required IAuthTokenService tokenService,
  }) : _apiClient = apiClient,
       _tokenService = tokenService;

  /// Exécute une requête avec gestion automatique du refresh token
  Future<ApiResponse> _executeWithRetry(
    Future<ApiResponse> Function(String token) request,
    String context,
  ) async {
    final token = await _tokenService.getAccessToken();

    try {
      return await request(token);
    } on ServerException catch (e) {
      final isAuthError = e.message.toLowerCase().contains('401') ||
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
            context: 'AuthenticatedApiClient.tokenRefreshFailed',
          );
        }
      }

      rethrow;
    }
  }

  /// GET request with automatic token management
  Future<ApiResponse> get({
    required String url,
    Map<String, String>? additionalHeaders,
    Duration? timeout,
    String? context,
  }) async {
    return _executeWithRetry(
      (token) => _apiClient.get(
        url: url,
        headers: {
          'Authorization': 'Bearer $token',
          if (additionalHeaders != null) ...additionalHeaders,
        },
        timeout: timeout,
        context: context,
      ),
      context ?? 'GET',
    );
  }

  /// POST request with automatic token management
  Future<ApiResponse> post({
    required String url,
    required Map<String, dynamic> body,
    Map<String, String>? additionalHeaders,
    Duration? timeout,
    String? context,
  }) async {
    return _executeWithRetry(
      (token) => _apiClient.post(
        url: url,
        headers: {
          'Authorization': 'Bearer $token',
          if (additionalHeaders != null) ...additionalHeaders,
        },
        body: body,
        timeout: timeout,
        context: context,
      ),
      context ?? 'POST',
    );
  }

  /// PUT request with automatic token management
  Future<ApiResponse> put({
    required String url,
    required Map<String, dynamic> body,
    Map<String, String>? additionalHeaders,
    Duration? timeout,
    String? context,
  }) async {
    return _executeWithRetry(
      (token) => _apiClient.put(
        url: url,
        headers: {
          'Authorization': 'Bearer $token',
          if (additionalHeaders != null) ...additionalHeaders,
        },
        body: body,
        timeout: timeout,
        context: context,
      ),
      context ?? 'PUT',
    );
  }

  /// DELETE request with automatic token management
  Future<ApiResponse> delete({
    required String url,
    Map<String, String>? additionalHeaders,
    Duration? timeout,
    String? context,
  }) async {
    return _executeWithRetry(
      (token) => _apiClient.delete(
        url: url,
        headers: {
          'Authorization': 'Bearer $token',
          if (additionalHeaders != null) ...additionalHeaders,
        },
        timeout: timeout,
        context: context,
      ),
      context ?? 'DELETE',
    );
  }
}
