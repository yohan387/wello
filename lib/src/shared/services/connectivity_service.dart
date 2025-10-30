import 'package:connectivity_plus/connectivity_plus.dart';

/// Interface abstraite pour les services de connectivité
///
/// Permet de vérifier l'état de la connexion Internet
abstract interface class IConnectivityService {
  /// Vérifie si l'appareil a une connexion Internet
  ///
  /// Retourne `true` si connecté (WiFi ou données mobiles)
  /// Retourne `false` si aucune connexion
  Future<bool> hasConnection();

  /// Retourne le type de connexion actuel
  Future<List<ConnectivityResult>> getCurrentConnectivity();

  /// Stream des changements de connectivité
  Stream<List<ConnectivityResult>> get onConnectivityChanged;
}

/// Implémentation concrète du service de connectivité
///
/// Utilise le package connectivity_plus pour vérifier l'état de la connexion
class ConnectivityService implements IConnectivityService {
  final Connectivity _connectivity;

  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  @override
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

  @override
  Future<List<ConnectivityResult>> getCurrentConnectivity() async {
    return await _connectivity.checkConnectivity();
  }

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      _connectivity.onConnectivityChanged;
}
