import 'dart:developer';
import 'package:dartz/dartz.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/shared/network/network_info.dart';
import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';
import 'package:welloo_sdk/src/features/authentication/data/i_auth_token_service.dart';
import 'package:welloo_sdk/src/features/authentication/data/i_authentication_data_source.dart';
import 'package:welloo_sdk/src/features/authentication/data/i_client_local_storage_service.dart';
import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/errors/app_failures.dart';

class AuthRepository {
  final IClientLocalStorageService _clientStorage;
  final IAuthenticationDataSource _remoteDataSource;
  final IAuthTokenService _tokenService;
  final INetworkInfo _networkInfo;

  AuthRepository({
    required IClientLocalStorageService clientStorage,
    required IAuthenticationDataSource remoteDataSource,
    required IAuthTokenService tokenService,
    required INetworkInfo networkInfo,
  }) : _clientStorage = clientStorage,
       _remoteDataSource = remoteDataSource,
       _tokenService = tokenService,
       _networkInfo = networkInfo;

  ResultFuture<Client> registerClient({
    required String accessToken,
    required String refreshToken,
  }) async {
    try {
      log('AuthRepository: Registering client...');

      final isConnected = await _networkInfo.isConnected;
      if (!isConnected) {
        return const Left(NetworkFailure());
      }

      final client = await _remoteDataSource.getUserInfo(accessToken);
      await _tokenService.saveTokens(accessToken, refreshToken);
      await _clientStorage.saveClient(client);

      log(
        'AuthRepository: Client registered successfully (${client.fullName})',
      );
      return Right(client);
    } on ServerException catch (e) {
      log('AuthRepository: Server error: $e');
      await _cleanupFailedRegistration();
      return const Left(ServerFailure());
    } on NetworkException catch (e) {
      log('AuthRepository: Network error: $e');
      await _cleanupFailedRegistration();
      return const Left(NetworkFailure());
    } on CacheException catch (e) {
      log('AuthRepository: Cache error: $e');
      await _cleanupFailedRegistration();
      return const Left(CacheFailure());
    } on AuthenticationException catch (e) {
      log('AuthRepository: Auth error: $e');
      await _cleanupFailedRegistration();
      return const Left(AuthFailure());
    } catch (e) {
      log('AuthRepository: Unknown error: $e');
      await _cleanupFailedRegistration();
      return const Left(UnknownFailure());
    }
  }

  ResultVoid logout() async {
    try {
      log('AuthRepository: Logging out...');
      await _tokenService.clearTokens();
      await _clientStorage.clear();
      log('AuthRepository: User logged out');
      return const Right(null);
    } on CacheException catch (e) {
      log('AuthRepository: Error during logout: $e');
      return const Left(CacheFailure());
    } catch (e) {
      log('AuthRepository: Unknown error during logout: $e');
      return const Left(UnknownFailure());
    }
  }

  ResultFuture<bool> isUserRegistered() async {
    try {
      final isRegistered = await _clientStorage.isUserRegistered();
      return Right(isRegistered);
    } on CacheException catch (e) {
      log('AuthRepository: Error checking registration: $e');
      return const Left(CacheFailure());
    } catch (e) {
      log('AuthRepository: Unknown error checking registration: $e');
      return const Left(UnknownFailure());
    }
  }

  ResultFuture<Client> getCurrentClient() async {
    try {
      final client = await _clientStorage.getClient();
      if (client == null) {
        return const Left(AuthFailure());
      }
      return Right(client);
    } on CacheException catch (e) {
      log('AuthRepository: Error getting client: $e');
      return const Left(CacheFailure());
    } catch (e) {
      log('AuthRepository: Unknown error getting client: $e');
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
      log('AuthRepository: Error getting wallet: $e');
      return const Left(CacheFailure());
    } catch (e) {
      log('AuthRepository: Unknown error getting wallet: $e');
      return const Left(UnknownFailure());
    }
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
