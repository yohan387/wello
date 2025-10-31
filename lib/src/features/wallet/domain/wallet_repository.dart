import 'dart:developer';
import 'package:welloo_sdk/src/features/authentication/data/auth_token_service.dart';
import 'package:welloo_sdk/src/features/authentication/data/client_local_storage_service.dart';
import 'package:welloo_sdk/src/features/wallet/data/wallet_remote_datasource.dart';
import 'package:welloo_sdk/src/features/wallet/data/mock_wallet_remote_datasource.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/config/sdk_config.dart';

/// Repository for managing wallet operations
///
/// Handles fetching balance and updating local wallet data
class WalletRepository {
  final WalletRemoteDataSource _remoteDataSource;
  final MockWalletRemoteDataSource _mockDataSource;
  final ClientLocalStorageService _clientStorage;
  final AuthTokenService _tokenService;

  WalletRepository({
    required WalletRemoteDataSource remoteDataSource,
    required MockWalletRemoteDataSource mockDataSource,
    required ClientLocalStorageService clientStorage,
    required AuthTokenService tokenService,
  })  : _remoteDataSource = remoteDataSource,
        _mockDataSource = mockDataSource,
        _clientStorage = clientStorage,
        _tokenService = tokenService;

  /// Get current wallet balance and update local storage
  ///
  /// Fetches the latest balance from API (or mock) and updates local wallet
  /// Returns updated Wallet with current balance
  Future<Wallet> getBalance() async {
    try {
      log('WalletRepository: Fetching wallet balance...');

      // Get current wallet from local storage
      final currentWallet = await _clientStorage.getWallet();
      if (currentWallet == null) {
        throw Exception('No wallet found. User must be registered first.');
      }

      Wallet updatedWallet;

      if (SdkConfig.mockMode) {
        // Use mock data source
        log('WalletRepository: Using mock mode');
        updatedWallet = await _mockDataSource.getBalance(currentWallet.id);

        // Preserve phone number from current wallet
        updatedWallet = updatedWallet.copyWith(
          telephone: currentWallet.telephone,
        );
      } else {
        // Use real API
        log('WalletRepository: Using real API');

        // Get access token
        final accessToken = await _tokenService.getValidAccessToken();
        if (accessToken.isEmpty) {
          throw Exception('No access token found. User must be logged in.');
        }

        updatedWallet = await _remoteDataSource.getBalance(
          accessToken,
          currentWallet.id,
        );
      }

      // Update local storage with new balance
      final currentClient = await _clientStorage.getClient();
      if (currentClient != null) {
        final updatedClient = currentClient.copyWith(wallet: updatedWallet);
        await _clientStorage.saveClient(updatedClient);
        log('WalletRepository: Wallet balance updated: ${updatedWallet.solde} FCFA');
      }

      return updatedWallet;
    } catch (e) {
      log('WalletRepository: Error fetching balance: $e');
      rethrow;
    }
  }

  /// Get current wallet from local storage (without refreshing from API)
  Future<Wallet?> getCurrentWallet() async {
    return await _clientStorage.getWallet();
  }
}
