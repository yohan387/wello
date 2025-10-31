import 'dart:developer';
import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';

class MockAuthenticationRemoteDataSource {
  Future<Client> getUserInfo(String accessToken) async {
    log('MockAuthenticationRemoteDataSource: Returning mock user info');

    await Future.delayed(const Duration(milliseconds: 500));

    final mockWallet = Wallet(
      id: 'mock-wallet-${DateTime.now().millisecondsSinceEpoch}',
      telephone: '0123456789',
      solde: 150000.0,
    );

    return Client(
      nom: 'Doe',
      prenoms: 'John',
      isKycOk: true,
      wallet: mockWallet,
    );
  }
}
