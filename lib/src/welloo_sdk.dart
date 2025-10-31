import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/authentication/domain/auth_repository.dart';
import 'package:welloo_sdk/src/features/wallet/domain/wallet_repository.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_flow.dart';
import 'package:welloo_sdk/src/shared/di/dependencies.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';
import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';

/// Welloo SDK - Simplified MVC Architecture
class WellooSdk {
  static bool _initialized = false;

  WellooSdk._internal();

  factory WellooSdk() {
    if (!_initialized) {
      throw Exception(
        'WellooSdk must be initialized. Call WellooSdk.init() first.',
      );
    }
    return WellooSdk._internal();
  }

  // Service accessors
  AuthRepository get _authRepo => sl<AuthRepository>();
  ProviderRepository get _providerRepo => sl<ProviderRepository>();
  WalletRepository get _walletRepo => sl<WalletRepository>();

  /// Initialize the SDK
  ///
  /// [mockMode] If true, all API calls are mocked (useful for testing)
  static Future<void> init({bool mockMode = false}) async {
    if (!_initialized) {
      await Dependencies.init(mockMode: mockMode);
      _initialized = true;
    }
  }

  /// Dispose SDK resources
  static Future<void> dispose() async {
    await Dependencies.dispose();
    _initialized = false;
  }

  // ========== User Registration Methods ==========

  /// Register client with access and refresh tokens
  /// Fetches user info from backend and stores it locally
  /// Returns true if registration successful, false otherwise
  Future<bool> registerClient({
    required String accessToken,
    required String refreshToken,
  }) async {
    return await _authRepo.registerClient(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }

  /// Logout user and clear all stored data
  Future<void> logout() async {
    await _authRepo.logout();
  }

  /// Check if user is currently registered
  Future<bool> isUserRegistered() async {
    return await _authRepo.isUserRegistered();
  }

  /// Get current registered client
  Future<Client?> getCurrentClient() async {
    return await _authRepo.getCurrentClient();
  }

  /// Get current wallet (helper method)
  Future<Wallet?> getCurrentWallet() async {
    return await _authRepo.getCurrentWallet();
  }

  /// Refresh wallet balance from API
  /// Fetches latest balance and updates local storage
  /// Returns updated Wallet with current balance
  Future<Wallet> refreshBalance() async {
    return await _walletRepo.getBalance();
  }

  // ========== Transaction Methods ==========

  /// Initialize deposit transaction flow
  /// User must be registered before calling this method
  Future<TransactionResult> initDeposit({required BuildContext context}) async {
    // Ensure user is registered
    await _authRepo.ensureUserRegistered();

    // Get current wallet infos
    final wallet = await _authRepo.getCurrentWallet();
    if (wallet == null) {
      throw Exception('Wallet not found');
    }

    if (!context.mounted) {
      return TransactionResult.failed("Context not mounted");
    }
    final result = await Navigator.of(context).push<TransactionResult>(
      MaterialPageRoute(
        builder: (_) => TransactionFlow(
          transactionType: TransactionType.deposit,
          providerRepo: _providerRepo,
          senderWallet: wallet,
          buildRequest: (data) => DepositRequest(
            providerCode: data.providerCode,
            amount: data.amount,
            senderPhoneNumber: data.phoneNumber,
            receiverPhoneNumber: wallet.telephone, // From registered wallet
          ),
        ),
      ),
    );

    return result ?? TransactionResult.canceled();
  }

  /// Initialize transfer transaction flow
  /// User must be registered before calling this method
  Future<TransactionResult> initTransfer({
    required BuildContext context,
  }) async {
    // Ensure user is registered
    await _authRepo.ensureUserRegistered();

    // Get current wallet infos
    final wallet = await _authRepo.getCurrentWallet();
    if (wallet == null) {
      throw Exception('Wallet not found');
    }

    if (!context.mounted) {
      return TransactionResult.failed("Context not mounted");
    }
    final result = await Navigator.of(context).push<TransactionResult>(
      MaterialPageRoute(
        builder: (_) => TransactionFlow(
          transactionType: TransactionType.transfer,
          providerRepo: _providerRepo,
          senderPhoneNumber: wallet.telephone,
          senderWallet: wallet,
          buildRequest: (data) => TransferRequest(
            providerCode: data.providerCode,
            amount: data.amount,
            senderPhoneNumber: wallet.telephone,
            recipientPhoneNumber: data.phoneNumber,
          ),
        ),
      ),
    );

    return result ?? TransactionResult.canceled();
  }

  /// Initialize payment transaction flow
  /// User must be registered before calling this method
  Future<TransactionResult> initPayment({
    required BuildContext context,
    required String merchantId,
  }) async {
    // Ensure user is registered
    await _authRepo.ensureUserRegistered();

    // Get current wallet infos
    final wallet = await _authRepo.getCurrentWallet();
    if (wallet == null) {
      throw Exception('Wallet not found');
    }

    if (!context.mounted) {
      return TransactionResult.failed("Context not mounted");
    }
    final result = await Navigator.of(context).push<TransactionResult>(
      MaterialPageRoute(
        builder: (_) => TransactionFlow(
          transactionType: TransactionType.payment,
          providerRepo: _providerRepo,
          senderWallet: wallet,
          buildRequest: (data) => PaymentRequest(
            providerCode: data.providerCode,
            amount: data.amount,
            payerPhoneNumber: data.phoneNumber,
            merchantId: merchantId,
          ),
        ),
      ),
    );

    return result ?? TransactionResult.canceled();
  }
}
