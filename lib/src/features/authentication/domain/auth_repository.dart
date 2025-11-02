import 'dart:developer';
import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';
import 'package:welloo_sdk/src/shared/data/i_auth_token_service.dart';
import 'package:welloo_sdk/src/features/authentication/data/i_authentication_data_source.dart';
import 'package:welloo_sdk/src/shared/data/i_client_local_storage_service.dart';
import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/errors/app_failures.dart';
import 'package:welloo_sdk/src/shared/network/network_info.dart';
import 'package:welloo_sdk/src/shared/repository/base_repository_mixin.dart';

class AuthRepository with BaseRepositoryMixin {
  final IClientLocalStorageService _clientStorage;
  final IAuthenticationDataSource _remoteDataSource;
  final IAuthTokenService _tokenService;

  @override
  final INetworkInfo networkInfo;

  AuthRepository({
    required IClientLocalStorageService clientStorage,
    required IAuthenticationDataSource remoteDataSource,
    required IAuthTokenService tokenService,
    required this.networkInfo,
  }) : _clientStorage = clientStorage,
       _remoteDataSource = remoteDataSource,
       _tokenService = tokenService;

  ResultFuture<Client> registerClient({
    required String accessToken,
    required String refreshToken,
  }) {
    return executeWithConnectionCheck(() async {
      log('AuthRepository: Registering client...');

      try {
        final client = await _remoteDataSource.getUserInfo(accessToken);
        await _tokenService.saveTokens(accessToken, refreshToken);
        await _clientStorage.saveClient(client);

        log(
          'AuthRepository: Client registered successfully (${client.fullName})',
        );
        return client;
      } catch (e) {
        // Cleanup on any error
        await _cleanupFailedRegistration();
        rethrow;
      }
    });
  }

  ResultVoid logout() {
    return executeWithFailureHandling(() async {
      log('AuthRepository: Logging out...');
      await _tokenService.clearTokens();
      await _clientStorage.clear();
      log('AuthRepository: User logged out');
    });
  }

  ResultFuture<bool> isUserRegistered() {
    return executeWithFailureHandling(() async {
      final isRegistered = await _clientStorage.isUserRegistered();
      return isRegistered;
    });
  }

  ResultFuture<Client> getCurrentClient() {
    return executeWithFailureHandling(() async {
      final client = await _clientStorage.getClient();
      if (client == null) {
        throw const AuthFailure();
      }
      return client;
    });
  }

  ResultFuture<Wallet> getCurrentWallet() {
    return executeWithFailureHandling(() async {
      final wallet = await _clientStorage.getWallet();
      if (wallet == null) {
        throw const AuthFailure();
      }
      return wallet;
    });
  }

  Future<void> _cleanupFailedRegistration() async {
    try {
      await _tokenService.clearTokens();
      await _clientStorage.clear();
    } catch (e) {
      log('AuthRepository: Error during cleanup: $e');
    }
  }
}
