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

    switch (response.statusCode) {
      case 400:
        return ServerException(
          message: 'Requête invalide',
          error: errorMessage ?? 'Les paramètres de la requête sont invalides',
          context: 'Problème de requête dans ApiClient',
        );

      case 401:
        return ServerException(
          message: 'Non autorisé',
          error:
              errorMessage ?? 'Authentification requise pour accéder à l\'API',
          context: 'Problème d\'authentification dans ApiClient',
        );

      case 403:
        return ServerException(
          message: 'Accès interdit',
          error: errorMessage ?? 'Vous n\'avez pas accès à cette ressource',
          context: 'Problème d\'accès dans ApiClient',
        );

      case 404:
        return ServerException(
          message: 'Ressource introuvable',
          error: errorMessage ?? 'La ressource demandée n\'existe pas',
          context: 'Problème de requête dans ApiClient',
        );

      case 408:
        return ServerException(
          message: 'Délai d\'attente dépassé',
          error: errorMessage ?? 'La requête a pris trop de temps',
          context: 'Problème de timeout dans ApiClient',
        );

      case 409:
        return ServerException(
          message: 'Un conflit est survenu lors du traitement',
          error: errorMessage ?? 'Un conflit est survenu lors du traitement',
          context: 'Problème de conflit dans ApiClient',
        );

      case 422:
        return ServerException(
          message: 'Les données fournies sont invalides',
          error: errorMessage ?? 'Les données fournies sont invalides',
          context: 'Problème de validation dans ApiClient',
        );

      case 429:
        return ServerException(
          message: 'Limite de requêtes atteinte, veuillez réessayer plus tard',
          error:
              errorMessage ??
              'Limite de requêtes atteinte, veuillez réessayer plus tard',
          context: 'Problème de limitation dans ApiClient',
        );

      case 500:
        return ServerException(
          message: 'Erreur serveur',
          error: errorMessage ?? 'Le serveur rencontre des problèmes',
          context: 'Problème de serveur dans ApiClient',
        );

      case 502:
        return ServerException(
          message: 'Passerelle incorrecte',
          error: errorMessage ?? 'Le serveur a reçu une réponse invalide',
          context: context ?? 'HttpErrorMapper.mapHttpError',
        );

      case 503:
        return ServerException(
          message: 'Service indisponible',
          error: errorMessage ?? 'Le service est temporairement indisponible',
          context: context ?? 'HttpErrorMapper.mapHttpError',
        );

      case 504:
        return ServerException(
          message: 'Délai d\'attente de la passerelle',
          error: errorMessage ?? 'La passerelle n\'a pas répondu à temps',
          context: context ?? 'HttpErrorMapper.mapHttpError',
        );

      default:
        if (response.statusCode >= 500) {
          return ServerException(
            message: 'Erreur serveur',
            error:
                errorMessage ??
                'Le serveur rencontre des problèmes (${response.statusCode})',
            context: context ?? 'HttpErrorMapper.mapHttpError',
          );
        } else if (response.statusCode >= 400) {
          return ServerException(
            message: 'Erreur client',
            error:
                errorMessage ??
                'Erreur lors de la requête (${response.statusCode})',
            context: context ?? 'HttpErrorMapper.mapHttpError',
          );
        } else {
          return ServerException(
            message: 'Erreur inconnue',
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
