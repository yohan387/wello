import 'dart:developer';

import 'package:welloo_sdk/src/features/transactions/controllers/transaction_controller.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/transactions/domain/usecases/process_wave_deposit_usecase.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';

/// Specialized controller for deposit transactions
///
/// Extends TransactionController with deposit-specific logic,
/// particularly for Wave deposits which require launching the app and polling.
class DepositController extends TransactionController {
  final ProcessWaveDepositUseCase _processWaveDepositUseCase;

  DepositController({
    required super.providerRepo,
    required ProcessWaveDepositUseCase processWaveDepositUseCase,
    super.senderWallet,
  })  : _processWaveDepositUseCase = processWaveDepositUseCase,
        super(
          transactionType: TransactionType.deposit,
        );

  /// Process a deposit transaction
  ///
  /// This method handles both standard deposits and Wave deposits
  /// (which require launching the app and polling).
  @override
  Future<TransactionResult> process(TransactionRequest request) async {
    if (request is! DepositRequest) {
      throw ArgumentError(
        'DepositController can only process DepositRequest, got ${request.runtimeType}',
      );
    }

    // Check if this is a Wave deposit
    if (request.providerCode == ProvidersCode.wave) {
      return _processWaveDeposit(request);
    }

    // For other providers, use the standard flow
    return super.process(request);
  }

  /// Process a Wave deposit with app launch and polling
  Future<TransactionResult> _processWaveDeposit(DepositRequest request) async {
    // Set processing state
    setTransactionState(const TransactionProcessing());

    log('DepositController: Processing Wave deposit for ${request.amount}');

    try {
      final result = await _processWaveDepositUseCase.execute(request);

      return result.fold(
        (failure) {
          log('DepositController: Wave deposit failed: ${failure.userMessage}');
          setTransactionState(TransactionError(failure.userMessage));
          throw Exception(failure.userMessage);
        },
        (transactionResult) {
          log('DepositController: Wave deposit completed with status ${transactionResult.status}');
          setTransactionState(TransactionSuccess(transactionResult));
          return transactionResult;
        },
      );
    } catch (e) {
      log('DepositController: Wave deposit error: $e');
      // Error state already set in the fold's left branch
      rethrow;
    }
  }
}
