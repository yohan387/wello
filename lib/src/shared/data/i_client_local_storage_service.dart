import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';

abstract class IClientLocalStorageService {
  Future<void> saveClient(Client client);

  Future<Client?> getClient();

  Future<Wallet?> getWallet();

  Future<bool> isUserRegistered();

  Future<void> clear();
}
