import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';
import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';

/// Interface abstraite du repository Authentication
///
/// Définit les opérations disponibles pour gérer l'authentification
abstract class AuthRepository {
  /// Enregistre un client avec les tokens OAuth
  ///
  /// Met à jour le cache local avec les informations du client
  /// Sauvegarde les tokens pour les requêtes futures
  ResultFuture<Client> registerClient({
    required String accessToken,
    required String refreshToken,
  });

  /// Déconnecte l'utilisateur actuel
  ///
  /// Efface les tokens et les données client du stockage local
  ResultVoid logout();

  /// Vérifie si un utilisateur est enregistré
  ///
  /// Retourne true si un client est présent dans le cache local
  ResultFuture<bool> isUserRegistered();

  /// Récupère le client actuellement connecté depuis le cache
  ///
  /// Lance une exception si aucun client n'est trouvé
  ResultFuture<Client> getCurrentClient();

  /// Récupère le wallet actuel depuis le cache
  ///
  /// Lance une exception si aucun wallet n'est trouvé
  ResultFuture<Wallet> getCurrentWallet();
}
