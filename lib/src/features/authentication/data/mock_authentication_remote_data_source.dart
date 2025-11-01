import 'dart:developer' as dev;
import 'dart:math';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/features/authentication/data/i_authentication_data_source.dart';
import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';

class AuthenticationMockDataSource implements IAuthenticationDataSource {
  static const double _failureRate = 0.3;
  final Random _random = Random();

  @override
  Future<Client> getUserInfo(String accessToken) async {
    dev.log('AuthenticationMockDataSource: Simulating API call');

    await Future.delayed(const Duration(milliseconds: 500));

    if (_random.nextDouble() < _failureRate) {
      dev.log('AuthenticationMockDataSource: Simulating failure (30% chance)');
      throw ServerException(
        message: 'Échec simulé de récupération des informations utilisateur',
        error: 'Mock failure',
        context: 'AuthenticationMockDataSource.getUserInfo',
      );
    }

    dev.log('AuthenticationMockDataSource: Returning mock user info');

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
