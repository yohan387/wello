import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/shared/errors/error.dart';

/// Mappe les erreurs HTTP en ApiException
class HttpErrorMapper {
  /// Mappe une réponse HTTP d'erreur en ApiException
  static ApiException mapHttpError(
    http.Response response, {
    String? context,
  }) {
    final errorMessage = _extractErrorMessage(response);
    final contextPrefix = context != null ? '[$context] ' : '';

    switch (response.statusCode) {
      case 400:
        return ApiException(
          message: '${contextPrefix}Requête invalide',
          description:
              errorMessage ?? 'Les paramètres de la requête sont invalides',
          statusCode: 400,
        );

      case 401:
        return ApiException(
          message: '${contextPrefix}Non autorisé',
          description:
              errorMessage ?? 'Authentification requise pour accéder à l\'API',
          statusCode: 401,
        );

      case 403:
        return ApiException(
          message: '${contextPrefix}Accès interdit',
          description: errorMessage ?? 'Vous n\'avez pas accès à cette ressource',
          statusCode: 403,
        );

      case 404:
        return ApiException(
          message: '${contextPrefix}Ressource introuvable',
          description: errorMessage ?? 'La ressource demandée n\'existe pas',
          statusCode: 404,
        );

      case 408:
        return ApiException(
          message: '${contextPrefix}Délai d\'attente dépassé',
          description: errorMessage ?? 'La requête a pris trop de temps',
          statusCode: 408,
        );

      case 409:
        return ApiException(
          message: '${contextPrefix}Conflit',
          description: errorMessage ?? 'Un conflit est survenu lors du traitement',
          statusCode: 409,
        );

      case 422:
        return ApiException(
          message: '${contextPrefix}Entité non traitable',
          description: errorMessage ?? 'Les données fournies sont invalides',
          statusCode: 422,
        );

      case 429:
        return ApiException(
          message: '${contextPrefix}Trop de requêtes',
          description:
              errorMessage ?? 'Limite de requêtes atteinte, veuillez réessayer plus tard',
          statusCode: 429,
        );

      case 500:
        return ApiException(
          message: '${contextPrefix}Erreur serveur',
          description: errorMessage ?? 'Le serveur rencontre des problèmes',
          statusCode: 500,
        );

      case 502:
        return ApiException(
          message: '${contextPrefix}Passerelle incorrecte',
          description: errorMessage ?? 'Le serveur a reçu une réponse invalide',
          statusCode: 502,
        );

      case 503:
        return ApiException(
          message: '${contextPrefix}Service indisponible',
          description:
              errorMessage ?? 'Le service est temporairement indisponible',
          statusCode: 503,
        );

      case 504:
        return ApiException(
          message: '${contextPrefix}Délai d\'attente de la passerelle',
          description: errorMessage ?? 'La passerelle n\'a pas répondu à temps',
          statusCode: 504,
        );

      default:
        if (response.statusCode >= 500) {
          return ApiException(
            message: '${contextPrefix}Erreur serveur',
            description:
                errorMessage ?? 'Le serveur rencontre des problèmes (${response.statusCode})',
            statusCode: response.statusCode,
          );
        } else if (response.statusCode >= 400) {
          return ApiException(
            message: '${contextPrefix}Erreur client',
            description:
                errorMessage ?? 'Erreur lors de la requête (${response.statusCode})',
            statusCode: response.statusCode,
          );
        } else {
          return ApiException(
            message: '${contextPrefix}Erreur inconnue',
            description: errorMessage ?? 'Code HTTP: ${response.statusCode}',
            statusCode: response.statusCode,
          );
        }
    }
  }

  /// Extrait le message d'erreur du corps de la réponse HTTP
  static String? _extractErrorMessage(http.Response response) {
    try {
      if (response.body.isEmpty) {
        return null;
      }

      final jsonResponse = json.decode(utf8.decode(response.bodyBytes));

      if (jsonResponse is Map<String, dynamic>) {
        // Essaie différentes clés communes pour les messages d'erreur
        return jsonResponse['message'] as String? ??
            jsonResponse['error'] as String? ??
            jsonResponse['description'] as String? ??
            jsonResponse['error_description'] as String? ??
            jsonResponse['detail'] as String?;
      }

      return null;
    } catch (e) {
      // Si impossible de parser, retourne null
      return null;
    }
  }
}
