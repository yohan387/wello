import 'package:http/http.dart' as http;

/// Représente une réponse API réussie
class ApiResponse {
  /// Code de statut HTTP
  final int statusCode;

  /// Corps de la réponse décodé (JSON)
  final Map<String, dynamic> data;

  /// Headers de la réponse
  final Map<String, String> headers;

  /// Réponse HTTP brute (optionnelle, pour cas avancés)
  final http.Response? rawResponse;

  const ApiResponse({
    required this.statusCode,
    required this.data,
    required this.headers,
    this.rawResponse,
  });

  /// Crée une ApiResponse depuis une réponse HTTP
  factory ApiResponse.fromHttpResponse(
    http.Response response,
    Map<String, dynamic> decodedData,
  ) {
    return ApiResponse(
      statusCode: response.statusCode,
      data: decodedData,
      headers: response.headers,
      rawResponse: response,
    );
  }

  /// Récupère une valeur du corps de la réponse
  T? get<T>(String key) {
    return data[key] as T?;
  }

  /// Vérifie si une clé existe dans la réponse
  bool contains(String key) {
    return data.containsKey(key);
  }

  /// Vérifie si la réponse indique un succès (2xx)
  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  @override
  String toString() {
    return 'ApiResponse(statusCode: $statusCode, data: $data)';
  }
}
