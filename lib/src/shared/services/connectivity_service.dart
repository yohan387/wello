import 'package:connectivity_plus/connectivity_plus.dart';

/// Service de gestion de la connectivité Internet
///
/// Permet de vérifier si l'appareil a une connexion Internet active
class ConnectivityService {
  final Connectivity _connectivity;

  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  /// Vérifie si l'appareil a une connexion Internet
  ///
  /// Retourne `true` si connecté (WiFi ou données mobiles)
  /// Retourne `false` si aucune connexion
  Future<bool> hasConnection() async {
    try {
      final List<ConnectivityResult> results =
          await _connectivity.checkConnectivity();

      // Vérifie si au moins une connexion est active
      return results.isNotEmpty &&
          !results.every((result) => result == ConnectivityResult.none);
    } catch (e) {
      // En cas d'erreur, on assume qu'il y a connexion
      // pour ne pas bloquer l'utilisateur
      return true;
    }
  }

  /// Retourne le type de connexion actuel
  Future<List<ConnectivityResult>> getCurrentConnectivity() async {
    return await _connectivity.checkConnectivity();
  }

  /// Stream des changements de connectivité
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      _connectivity.onConnectivityChanged;
}
