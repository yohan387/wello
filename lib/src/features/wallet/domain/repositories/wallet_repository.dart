import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';

/// Interface abstraite du repository Wallet
///
/// Définit les opérations disponibles pour gérer le wallet
abstract class WalletRepository {
  /// Récupère le solde actuel du wallet depuis l'API
  /// Met à jour le cache local avec les nouvelles données
  ResultFuture<Wallet> getBalance();

  /// Récupère le wallet actuel depuis le cache local
  /// Lance une exception si aucun wallet n'est trouvé
  ResultFuture<Wallet> getCurrentWallet();
}
