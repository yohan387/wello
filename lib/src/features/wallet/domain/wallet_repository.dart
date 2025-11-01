import 'dart:developer';
import 'package:dartz/dartz.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';
import 'package:welloo_sdk/src/shared/data/i_client_local_storage_service.dart';
import 'package:welloo_sdk/src/features/wallet/data/i_wallet_data_source.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/errors/app_failures.dart';

class WalletRepository {
  final IWalletDataSource _dataSource;
  final IClientLocalStorageService _clientStorage;

  WalletRepository({
    required IWalletDataSource dataSource,
    required IClientLocalStorageService clientStorage,
  }) : _dataSource = dataSource,
       _clientStorage = clientStorage;

  ResultFuture<Wallet> getBalance() async {
    try {
      log('WalletRepository: Fetching wallet balance...');

      final currentWallet = await _clientStorage.getWallet();
      if (currentWallet == null) {
        return const Left(
          AuthFailure('Aucun wallet trouvé. Utilisateur non enregistré.'),
        );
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
          'WalletRepository: Wallet balance updated: ${preservedWallet.solde} FCFA',
        );
      }

      return Right(preservedWallet);
    } on ServerException catch (e) {
      log('WalletRepository: Server error: $e');
      return const Left(ServerFailure());
    } on CacheException catch (e) {
      log('WalletRepository: Cache error: $e');
      return const Left(CacheFailure());
    } on AuthenticationException catch (e) {
      log('WalletRepository: Auth error: $e');
      return const Left(AuthFailure());
    } catch (e) {
      log('WalletRepository: Unknown error: $e');
      return const Left(UnknownFailure());
    }
  }

  ResultFuture<Wallet> getCurrentWallet() async {
    try {
      final wallet = await _clientStorage.getWallet();
      if (wallet == null) {
        return const Left(AuthFailure());
      }
      return Right(wallet);
    } on CacheException catch (e) {
      log('WalletRepository: Error getting wallet: $e');
      return const Left(CacheFailure());
    } catch (e) {
      log('WalletRepository: Unknown error getting wallet: $e');
      return const Left(UnknownFailure());
    }
  }
}
