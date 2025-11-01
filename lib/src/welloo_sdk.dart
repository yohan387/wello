import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/core/utils/result.dart';
import 'package:welloo_sdk/src/features/authentication/domain/auth_repository.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_flow.dart';
import 'package:welloo_sdk/src/shared/di/dependencies.dart';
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
      (failure) => Result.failure(failure.howToResolveError),
      (client) => Result.success(client),
    );
  }

  Future<Result<void>> logout() async {
    final result = await _authRepo.logout();

    return result.fold(
      (failure) => Result.failure(failure.howToResolveError),
      (_) => Result.success(null),
    );
  }

  Future<Result<bool>> isUserRegistered() async {
    final result = await _authRepo.isUserRegistered();

    return result.fold(
      (failure) => Result.failure(failure.howToResolveError),
      (isRegistered) => Result.success(isRegistered),
    );
  }

  Future<Result<Client>> getCurrentClient() async {
    final result = await _authRepo.getCurrentClient();

    return result.fold(
      (failure) => Result.failure(failure.howToResolveError),
      (client) => Result.success(client),
    );
  }

  Future<Result<Wallet>> getCurrentWallet() async {
    final result = await _authRepo.getCurrentWallet();

    return result.fold(
      (failure) => Result.failure(failure.howToResolveError),
      (wallet) => Result.success(wallet),
    );
  }

  Future<TransactionResult> initDeposit({required BuildContext context}) async {
    final walletResult = await _authRepo.getCurrentWallet();

    return walletResult.fold(
      (failure) => TransactionResult.failed(failure.howToResolveError),
      (wallet) async {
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
                receiverPhoneNumber: wallet.telephone,
              ),
            ),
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
      (failure) => TransactionResult.failed(failure.howToResolveError),
      (wallet) async {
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
      },
    );
  }

  Future<TransactionResult> initPayment({
    required BuildContext context,
    required String merchantId,
  }) async {
    final walletResult = await _authRepo.getCurrentWallet();

    return walletResult.fold(
      (failure) => TransactionResult.failed(failure.howToResolveError),
      (wallet) async {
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
      },
    );
  }
}
