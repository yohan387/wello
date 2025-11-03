import 'package:welloo_sdk/src/shared/entities/wallet.dart';

abstract class IWalletDataSource {
  Future<Wallet> getBalance(String walletId);
}
