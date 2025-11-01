import 'dart:developer';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/features/wallet/data/i_wallet_data_source.dart';

class MockWalletRemoteDataSource implements IWalletDataSource {
  @override
  Future<Wallet> getBalance(String walletId) async {
    log('MockWalletRemoteDataSource: Returning mock balance for wallet $walletId');

    await Future.delayed(const Duration(milliseconds: 500));

    return Wallet(
      id: walletId,
      telephone: '0000000000',
      solde: 500000.0,
    );
  }
}
