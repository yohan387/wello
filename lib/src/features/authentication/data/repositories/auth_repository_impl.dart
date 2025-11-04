import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';
import 'package:welloo_sdk/src/shared/data/i_auth_token_service.dart';
import 'package:welloo_sdk/src/features/authentication/data/i_authentication_data_source.dart';
import 'package:welloo_sdk/src/shared/data/i_client_local_storage_service.dart';
import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/errors/app_failures.dart';
import 'package:welloo_sdk/src/shared/network/network_info.dart';
import 'package:welloo_sdk/src/shared/repo/base_repository_mixin.dart';
import 'package:welloo_sdk/src/features/authentication/domain/repositories/auth_repository.dart';

/// Implémentation du repository Authentication
///
/// Gère l'authentification et la récupération des informations client
class AuthRepositoryImpl with BaseRepositoryMixin implements AuthRepository {
  final IClientLocalStorageService _clientStorage;
  final IAuthenticationDataSource _remoteDataSource;
  final IAuthTokenService _tokenService;

  @override
  final INetworkInfo networkInfo;

  AuthRepositoryImpl({
    required IClientLocalStorageService clientStorage,
    required IAuthenticationDataSource remoteDataSource,
    required IAuthTokenService tokenService,
    required this.networkInfo,
  }) : _clientStorage = clientStorage,
       _remoteDataSource = remoteDataSource,
       _tokenService = tokenService;

  @override
  ResultFuture<Client> registerClient({
    required String accessToken,
    required String refreshToken,
  }) {
    return safeExecute(() async {
      try {
        await _tokenService.saveTokens(accessToken, refreshToken);
        final client = await _remoteDataSource.getUserInfo(accessToken);
        await _clientStorage.saveClient(client);
        return client;
      } catch (e) {
        await _cleanupFailedRegistration();
        rethrow;
      }
    });
  }

  @override
  ResultVoid logout() {
    return safeExecute(checkConnection: false, () async {
      await _tokenService.clearTokens();
      await _clientStorage.clear();
    });
  }

  @override
  ResultFuture<bool> isUserRegistered() {
    return safeExecute(checkConnection: false, () async {
      final isRegistered = await _clientStorage.isUserRegistered();
      return isRegistered;
    });
  }

  @override
  ResultFuture<Client> getCurrentClient() {
    return safeExecute(checkConnection: false, () async {
      final client = await _clientStorage.getClient();
      if (client == null) {
        throw const AuthFailure();
      }
      return client;
    });
  }

  @override
  ResultFuture<Wallet> getCurrentWallet() {
    return safeExecute(checkConnection: false, () async {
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
    } catch (e) {}
  }
}
