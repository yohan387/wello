import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/features/wallet/domain/repositories/wallet_repository.dart';

/// UseCase pour récupérer le solde du wallet
///
/// Si [forceRefresh] est true, force la récupération depuis l'API
/// Sinon, retourne le wallet en cache
class GetWalletBalanceUseCase {
  final WalletRepository _repository;

  GetWalletBalanceUseCase(this._repository);

  ResultFuture<Wallet> call({bool forceRefresh = false}) {
    if (forceRefresh) {
      // Forcer le refresh depuis l'API
      return _repository.getBalance();
    } else {
      // Retourner le wallet en cache
      return _repository.getCurrentWallet();
    }
  }
}
