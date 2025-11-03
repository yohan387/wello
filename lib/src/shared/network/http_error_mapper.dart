import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';

/// Mappe les erreurs HTTP en ServerException
class HttpErrorMapper {
  /// Mappe une réponse HTTP d'erreur en ServerException
  static ServerException mapHttpError(
    http.Response response, {
    String? context,
  }) {
    final errorMessage = _extractErrorMessage(response);
    final contextPrefix = context != null ? '[$context] ' : '';

    switch (response.statusCode) {
      case 400:
        return ServerException(
          message: '${contextPrefix}Requête invalide',
          error: errorMessage ?? 'Les paramètres de la requête sont invalides',
          context: 'Problème de requête dans ApiClient',
        );

      case 401:
        return ServerException(
          message: '${contextPrefix}Non autorisé',
          error:
              errorMessage ?? 'Authentification requise pour accéder à l\'API',
          context: 'Problème d\'authentification dans ApiClient',
        );

      case 403:
        return ServerException(
          message: '${contextPrefix}Accès interdit',
          error: errorMessage ?? 'Vous n\'avez pas accès à cette ressource',
          context: 'Problème d\'accès dans ApiClient',
        );

      case 404:
        return ServerException(
          message: '${contextPrefix}Ressource introuvable',
          error: errorMessage ?? 'La ressource demandée n\'existe pas',
          context: 'Problème de requête dans ApiClient',
        );

      case 408:
        return ServerException(
          message: '${contextPrefix}Délai d\'attente dépassé',
          error: errorMessage ?? 'La requête a pris trop de temps',
          context: 'Problème de timeout dans ApiClient',
        );

      case 409:
        return ServerException(
          message: '${contextPrefix}Conflit',
          error: errorMessage ?? 'Un conflit est survenu lors du traitement',
          context: 'Problème de conflit dans ApiClient',
        );

      case 422:
        return ServerException(
          message: '${contextPrefix}Entité non traitable',
          error: errorMessage ?? 'Les données fournies sont invalides',
          context: 'Problème de validation dans ApiClient',
        );

      case 429:
        return ServerException(
          message: '${contextPrefix}Trop de requêtes',
          error:
              errorMessage ??
              'Limite de requêtes atteinte, veuillez réessayer plus tard',
          context: 'Problème de limitation dans ApiClient',
        );

      case 500:
        return ServerException(
          message: '${contextPrefix}Erreur serveur',
          error: errorMessage ?? 'Le serveur rencontre des problèmes',
          context: 'Problème de serveur dans ApiClient',
        );

      case 502:
        return ServerException(
          message: '${contextPrefix}Passerelle incorrecte',
          error: errorMessage ?? 'Le serveur a reçu une réponse invalide',
          context: context ?? 'HttpErrorMapper.mapHttpError',
        );

      case 503:
        return ServerException(
          message: '${contextPrefix}Service indisponible',
          error: errorMessage ?? 'Le service est temporairement indisponible',
          context: context ?? 'HttpErrorMapper.mapHttpError',
        );

      case 504:
        return ServerException(
          message: '${contextPrefix}Délai d\'attente de la passerelle',
          error: errorMessage ?? 'La passerelle n\'a pas répondu à temps',
          context: context ?? 'HttpErrorMapper.mapHttpError',
        );

      default:
        if (response.statusCode >= 500) {
          return ServerException(
            message: '${contextPrefix}Erreur serveur',
            error:
                errorMessage ??
                'Le serveur rencontre des problèmes (${response.statusCode})',
            context: context ?? 'HttpErrorMapper.mapHttpError',
          );
        } else if (response.statusCode >= 400) {
          return ServerException(
            message: '${contextPrefix}Erreur client',
            error:
                errorMessage ??
                'Erreur lors de la requête (${response.statusCode})',
            context: context ?? 'HttpErrorMapper.mapHttpError',
          );
        } else {
          return ServerException(
            message: '${contextPrefix}Erreur inconnue',
            error: errorMessage ?? 'Code HTTP: ${response.statusCode}',
            context: context ?? 'HttpErrorMapper.mapHttpError',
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
        return jsonResponse['message'] as String? ??
            jsonResponse['error'] as String? ??
            jsonResponse['description'] as String? ??
            jsonResponse['error_description'] as String? ??
            jsonResponse['detail'] as String? ??
            jsonResponse['detail']['detail'] as String?;
      }

      return null;
    } catch (e) {
      return null;
    }
  }
}
