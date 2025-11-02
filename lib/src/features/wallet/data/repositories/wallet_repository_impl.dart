import 'dart:developer';
import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';
import 'package:welloo_sdk/src/shared/data/i_client_local_storage_service.dart';
import 'package:welloo_sdk/src/features/wallet/data/i_wallet_data_source.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/errors/app_failures.dart';
import 'package:welloo_sdk/src/shared/network/network_info.dart';
import 'package:welloo_sdk/src/shared/repository/base_repository_mixin.dart';
import 'package:welloo_sdk/src/features/wallet/domain/repositories/wallet_repository.dart';

class WalletRepositoryImpl with BaseRepositoryMixin implements WalletRepository {
  final IWalletDataSource _dataSource;
  final IClientLocalStorageService _clientStorage;

  @override
  final INetworkInfo networkInfo;

  WalletRepositoryImpl({
    required IWalletDataSource dataSource,
    required IClientLocalStorageService clientStorage,
    required this.networkInfo,
  }) : _dataSource = dataSource,
       _clientStorage = clientStorage;

  @override
  ResultFuture<Wallet> getBalance() {
    return executeWithConnectionCheck(() async {
      log('WalletRepositoryImpl: Fetching wallet balance...');

      final currentWallet = await _clientStorage.getWallet();
      if (currentWallet == null) {
        throw const AuthFailure('Aucun wallet trouvé. Utilisateur non enregistré.');
      }

      final updatedWallet = await _dataSource.getBalance(currentWallet.id);

      final preservedWallet = updatedWallet.copyWith(
        telephone: currentWallet.telephone,
      );

      final currentClient = await _clientStorage.getClient();
      if (currentClient != null) {
        final updatedClient = currentClient.copyWith(wallet: preservedWallet);
        await _clientStorage.saveClient(updatedClient);
        log(
          'WalletRepositoryImpl: Wallet balance updated: ${preservedWallet.solde} FCFA',
        );
      }

      return preservedWallet;
    });
  }

  @override
  ResultFuture<Wallet> getCurrentWallet() {
    return executeWithFailureHandling(() async {
      final wallet = await _clientStorage.getWallet();
      if (wallet == null) {
        throw const AuthFailure();
      }
      return wallet;
    });
  }
}
