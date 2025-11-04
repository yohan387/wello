import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/features/wallet/domain/repositories/wallet_repository.dart';

/// UseCase pour rafraîchir le wallet depuis l'API
///
/// Force toujours la récupération depuis l'API et met à jour le cache
class RefreshWalletUseCase {
  final WalletRepository _repository;

  RefreshWalletUseCase(this._repository);

  ResultFuture<Wallet> call() {
    return _repository.getBalance();
  }
}
