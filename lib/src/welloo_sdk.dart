import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/models/transaction_request.dart';
import 'package:welloo_sdk/src/models/transaction_result.dart';
import 'package:welloo_sdk/src/models/transaction_type.dart';
import 'package:welloo_sdk/src/services/provider_registry.dart';
import 'package:welloo_sdk/src/views/transaction_flow.dart';
import 'package:welloo_sdk/src/infrastructure/backend_service.dart';
import 'package:welloo_sdk/src/infrastructure/dependencies.dart';
import 'package:welloo_sdk/src/infrastructure/local_storage_service.dart';
import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/errors/user_exceptions.dart';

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
  LocalStorageService get _storage => sl<LocalStorageService>();
  BackendService get _backend => sl<BackendService>();
  ProviderRegistry get _registry => sl<ProviderRegistry>();

  /// Initialize the SDK
  static Future<void> init() async {
    if (!_initialized) {
      await Dependencies.init();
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
    try {
      log('WellooSdk: Registering client...');

      // 1. Fetch user info from backend
      final client = await _backend.getUserInfo(accessToken);

      // 2. Save tokens
      await _storage.saveTokens(accessToken, refreshToken);

      // 3. Save client data
      await _storage.saveClient(client);

      log('WellooSdk: Client registered successfully (${client.fullName})');
      return true;
    } catch (e) {
      log('WellooSdk: Registration failed: $e');
      // Clear any partially saved data
      await _storage.clear();
      return false;
    }
  }

  /// Logout user and clear all stored data
  Future<void> logout() async {
    await _storage.clear();
    log('WellooSdk: User logged out');
  }

  /// Check if user is currently registered
  Future<bool> isUserRegistered() async {
    return await _storage.isUserRegistered();
  }

  /// Get current registered client
  Future<Client?> getCurrentClient() async {
    return await _storage.getClient();
  }

  /// Get current wallet (helper method)
  Future<Wallet?> getCurrentWallet() async {
    return await _storage.getWallet();
  }

  // ========== Private Helper Methods ==========

  /// Ensure user is registered before performing transactions
  Future<void> _ensureUserRegistered() async {
    final isRegistered = await isUserRegistered();
    if (!isRegistered) {
      throw UserNotRegisteredException();
    }
  }

  /// Get valid access token (auto-refresh if expired)
  Future<String> _getValidAccessToken() async {
    String? token = await _storage.getAccessToken();

    if (token == null) {
      throw UserNotRegisteredException();
    }

    //TODO: Add actual token expiration check
    // For now, we assume token is valid
    // In production, decode JWT and check exp claim

    return token;
  }

  /// Refresh expired access token
  Future<String> _refreshAccessToken() async {
    final refreshToken = await _storage.getRefreshToken();

    if (refreshToken == null) {
      throw TokenExpiredException();
    }

    try {
      final newAccessToken = await _backend.refreshAccessToken(refreshToken);
      await _storage.updateAccessToken(newAccessToken);
      log('WellooSdk: Access token refreshed');
      return newAccessToken;
    } catch (e) {
      log('WellooSdk: Token refresh failed: $e');
      throw TokenExpiredException();
    }
  }

  // ========== Transaction Methods ==========

  /// Initialize deposit transaction flow
  /// User must be registered before calling this method
  Future<TransactionResult> initDeposit({required BuildContext context}) async {
    // Ensure user is registered
    await _ensureUserRegistered();

    // Get wallet phone number
    final wallet = await getCurrentWallet();
    if (wallet == null) {
      throw UserNotRegisteredException('Wallet not found');
    }

    // Get valid access token
    final accessToken = await _getValidAccessToken();

    if (!context.mounted) {
      return TransactionResult.failed("Context not mounted");
    }
    final result = await Navigator.of(context).push<DepositResult>(
      MaterialPageRoute(
        builder: (_) => TransactionFlow(
          transactionType: TransactionType.deposit,
          registry: _registry,
          accessToken: accessToken,
          buildRequest: (data) => DepositRequest(
            providerCode: data.providerCode,
            amount: data.amount,
            senderPhoneNumber: data.phoneNumber,
            receiverPhoneNumber: wallet.telephone, // From registered wallet
          ),
        ),
      ),
    );

    return result ?? DepositResult.canceled();
  }

  /// Initialize withdraw transaction flow
  /// User must be registered before calling this method
  Future<TransactionResult> initWithdraw({
    required BuildContext context,
  }) async {
    // Ensure user is registered
    await _ensureUserRegistered();

    // Get wallet phone number
    final wallet = await getCurrentWallet();
    if (wallet == null) {
      throw UserNotRegisteredException('Wallet not found');
    }

    // Get valid access token
    final accessToken = await _getValidAccessToken();

    if (!context.mounted) {
      return TransactionResult.failed("Context not mounted");
    }
    final result = await Navigator.of(context).push<TransactionResult>(
      MaterialPageRoute(
        builder: (_) => TransactionFlow(
          transactionType: TransactionType.withdraw,
          registry: _registry,
          accessToken: accessToken,
          buildRequest: (data) => WithdrawRequest(
            providerCode: data.providerCode,
            amount: data.amount,
            senderPhoneNumber: wallet.telephone, // From registered wallet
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
    await _ensureUserRegistered();

    // Get valid access token
    final accessToken = await _getValidAccessToken();

    if (!context.mounted) {
      return TransactionResult.failed("Context not mounted");
    }
    final result = await Navigator.of(context).push<TransactionResult>(
      MaterialPageRoute(
        builder: (_) => TransactionFlow(
          transactionType: TransactionType.payment,
          registry: _registry,
          accessToken: accessToken,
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

  /// Initialize transfer transaction flow
  /// User must be registered before calling this method
  Future<TransactionResult> initTransfer({
    required BuildContext context,
  }) async {
    // Ensure user is registered
    await _ensureUserRegistered();

    // Get wallet phone number
    final wallet = await getCurrentWallet();
    if (wallet == null) {
      throw UserNotRegisteredException('Wallet not found');
    }

    // Get valid access token
    final accessToken = await _getValidAccessToken();

    if (!context.mounted) {
      return TransactionResult.failed("Context not mounted");
    }
    final result = await Navigator.of(context).push<TransactionResult>(
      MaterialPageRoute(
        builder: (_) => TransactionFlow(
          transactionType: TransactionType.transfer,
          registry: _registry,
          accessToken: accessToken,
          buildRequest: (data) => TransferRequest(
            providerCode: data.providerCode,
            amount: data.amount,
            senderPhoneNumber: wallet.telephone, // From registered wallet
            recipientPhoneNumber: data.phoneNumber,
          ),
        ),
      ),
    );

    return result ?? TransactionResult.canceled();
  }
}
