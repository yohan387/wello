import 'dart:developer';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';

/// Mock data source for wallet operations
///
/// Returns mock balance data for testing and development
class MockWalletRemoteDataSource {
  /// Get wallet balance (mock)
  ///
  /// Returns a mock wallet with a balance of 500,000 FCFA
  Future<Wallet> getBalance(String walletId) async {
    log('MockWalletRemoteDataSource: Returning mock balance for wallet $walletId');

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Return mock wallet with 500k FCFA balance
    return Wallet(
      id: walletId,
      telephone: '0000000000', // Will be updated from actual wallet
      solde: 500000.0, // 500,000 FCFA mock balance
    );
  }
}
