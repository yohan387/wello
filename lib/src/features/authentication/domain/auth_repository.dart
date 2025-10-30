import 'dart:developer';

import 'package:welloo_sdk/src/features/authentication/data/auth_token_service.dart';
import 'package:welloo_sdk/src/features/authentication/data/authentication_remote_data_source.dart';
import 'package:welloo_sdk/src/features/authentication/data/client_local_storage_service.dart';
import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/errors/user_exceptions.dart';

/// Repository for managing authentication and user data
/// Centralizes all authentication-related business logic
class AuthRepository {
  final ClientLocalStorageService _clientStorage;
  final AuthenticationRemoteDataSource _remoteDataSource;
  final AuthTokenService _tokenService;

  AuthRepository({
    required ClientLocalStorageService clientStorage,
    required AuthenticationRemoteDataSource remoteDataSource,
    required AuthTokenService tokenService,
  }) : _clientStorage = clientStorage,
       _remoteDataSource = remoteDataSource,
       _tokenService = tokenService;

  // ========== User Registration ==========

  /// Register client with access and refresh tokens
  /// Fetches user info from backend and stores it locally
  /// Returns true if registration successful, false otherwise
  Future<bool> registerClient({
    required String accessToken,
    required String refreshToken,
  }) async {
    try {
      log('AuthRepository: Registering client...');

      // 1. Fetch user info from backend
      final client = await _remoteDataSource.getUserInfo(accessToken);

      // 2. Save tokens
      await _tokenService.saveTokens(accessToken, refreshToken);

      // 3. Save client data
      await _clientStorage.saveClient(client);

      log(
        'AuthRepository: Client registered successfully (${client.fullName})',
      );
      return true;
    } catch (e) {
      log('AuthRepository: Registration failed: $e');
      // Clear any partially saved data
      await _tokenService.clearTokens();
      await _clientStorage.clear();
      return false;
    }
  }

  /// Logout user and clear all stored data
  Future<void> logout() async {
    await _tokenService.clearTokens();
    await _clientStorage.clear();
    log('AuthRepository: User logged out');
  }

  // ========== User Status ==========

  /// Check if user is currently registered
  Future<bool> isUserRegistered() async {
    return await _clientStorage.isUserRegistered();
  }

  /// Ensure user is registered (throws exception if not)
  Future<void> ensureUserRegistered() async {
    final isRegistered = await isUserRegistered();
    if (!isRegistered) {
      throw UserNotRegisteredException();
    }
  }

  // ========== User Data ==========

  /// Get current registered client
  Future<Client?> getCurrentClient() async {
    return await _clientStorage.getClient();
  }

  /// Get current wallet (helper method)
  Future<Wallet?> getCurrentWallet() async {
    return await _clientStorage.getWallet();
  }
}
