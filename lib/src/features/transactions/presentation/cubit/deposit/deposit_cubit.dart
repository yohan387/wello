import 'dart:developer';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_processing/transaction_processing_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/usecases/process_wave_deposit_usecase.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';

class DepositCubit extends TransactionProcessingCubit {
  final ProcessWaveDepositUseCase _processWaveDepositUseCase;

  DepositCubit({
    required ProviderRepository providerRepo,
    required ProcessWaveDepositUseCase processWaveDepositUseCase,
  })  : _processWaveDepositUseCase = processWaveDepositUseCase,
        super(providerRepo: providerRepo);

  @override
  Future<TransactionResult> process(TransactionRequest request) async {
    if (request is! DepositRequest) {
      throw ArgumentError(
        'DepositCubit can only process DepositRequest, got ${request.runtimeType}',
      );
    }

    if (request.providerCode == ProvidersCode.wave) {
      return _processWaveDeposit(request);
    }

    return super.process(request);
  }

  Future<TransactionResult> _processWaveDeposit(DepositRequest request) async {
    emit(Processing());

    log('DepositCubit: Processing Wave deposit for ${request.amount}');

    try {
      final result = await _processWaveDepositUseCase.execute(request);

      return result.fold(
        (failure) {
          log('DepositCubit: Wave deposit failed: ${failure.userMessage}');
          emit(ProcessingError(failure.userMessage));
          throw Exception(failure.userMessage);
        },
        (transactionResult) {
          log('DepositCubit: Wave deposit completed with status ${transactionResult.status}');
          emit(ProcessingSuccess(transactionResult));
          return transactionResult;
        },
      );
    } catch (e) {
      log('DepositCubit: Wave deposit error: $e');
      rethrow;
    }
  }
}
