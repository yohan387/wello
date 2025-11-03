import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/authentication/domain/repositories/auth_repository.dart';
import 'package:welloo_sdk/src/shared/di/dependencies.dart';
import 'package:welloo_sdk/src/shared/entities/result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/screens/deposit_flow.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/screens/transfer_flow.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/screens/payment_flow.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/screens/transaction_status_check_page.dart';
import 'package:welloo_sdk/src/features/providers/services/wave_provider_service.dart';

import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';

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

  Future<Result<Client>> registerClient({
    required String accessToken,
    required String refreshToken,
  }) async {
    final result = await _authRepo.registerClient(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    return result.fold(
      (failure) => Result.failure(failure.userMessage),
      (client) => Result.success(client),
    );
  }

  Future<Result<void>> logout() async {
    final result = await _authRepo.logout();

    return result.fold(
      (failure) => Result.failure(failure.userMessage),
      (_) => Result.success(null),
    );
  }

  Future<Result<bool>> isUserRegistered() async {
    final result = await _authRepo.isUserRegistered();

    return result.fold(
      (failure) => Result.failure(failure.userMessage),
      (isRegistered) => Result.success(isRegistered),
    );
  }

  Future<Result<Client>> getCurrentClient() async {
    final result = await _authRepo.getCurrentClient();

    return result.fold(
      (failure) => Result.failure(failure.userMessage),
      (client) => Result.success(client),
    );
  }

  Future<Result<Wallet>> getCurrentWallet() async {
    final result = await _authRepo.getCurrentWallet();

    return result.fold(
      (failure) => Result.failure(failure.userMessage),
      (wallet) => Result.success(wallet),
    );
  }

  Future<TransactionResult> initDeposit({required BuildContext context}) async {
    final walletResult = await _authRepo.getCurrentWallet();

    return walletResult.fold(
      (failure) => TransactionResult.failed(failure.userMessage),
      (wallet) async {
        if (!context.mounted) {
          return TransactionResult.failed("Context not mounted");
        }

        final result = await Navigator.of(context).push<TransactionResult>(
          MaterialPageRoute(
            builder: (_) =>
                DepositFlow(providerRepo: _providerRepo, wallet: wallet),
          ),
        );

        return result ?? TransactionResult.canceled();
      },
    );
  }

  Future<TransactionResult> initTransfer({
    required BuildContext context,
  }) async {
    final walletResult = await _authRepo.getCurrentWallet();

    return walletResult.fold(
      (failure) => TransactionResult.failed(failure.userMessage),
      (wallet) async {
        if (!context.mounted) {
          return TransactionResult.failed("Context not mounted");
        }

        final result = await Navigator.of(context).push<TransactionResult>(
          MaterialPageRoute(
            builder: (_) => TransferFlow(
              providerRepo: _providerRepo,
              wallet: wallet,
              senderPhoneNumber: wallet.telephone,
            ),
          ),
        );

        return result ?? TransactionResult.canceled();
      },
    );
  }

  Future<TransactionResult> initPayment({
    required BuildContext context,
    required String merchantId,
  }) async {
    final walletResult = await _authRepo.getCurrentWallet();

    return walletResult.fold(
      (failure) => TransactionResult.failed(failure.userMessage),
      (wallet) async {
        if (!context.mounted) {
          return TransactionResult.failed("Context not mounted");
        }

        final result = await Navigator.of(context).push<TransactionResult>(
          MaterialPageRoute(
            builder: (_) => PaymentFlow(
              providerRepo: _providerRepo,
              wallet: wallet,
              merchantId: merchantId,
            ),
          ),
        );

        return result ?? TransactionResult.canceled();
      },
    );
  }

  Future<TransactionResult> checkTransactionStatus({
    required BuildContext context,
    required String transactionId,
  }) async {
    if (!context.mounted) {
      return TransactionResult.failed("Context not mounted");
    }

    final result = await Navigator.of(context).push<TransactionResult>(
      MaterialPageRoute(
        builder: (_) => TransactionStatusCheckPage(
          transactionId: transactionId,
          waveService: sl<WaveProviderService>(),
        ),
      ),
    );

    return result ?? TransactionResult.canceled();
  }
}
