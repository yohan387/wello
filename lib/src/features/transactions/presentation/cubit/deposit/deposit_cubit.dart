import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_processing/transaction_processing_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/usecases/process_wave_deposit_usecase.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';

class DepositCubit extends TransactionProcessingCubit {
  final ProcessWaveDepositUseCase _processWaveDepositUseCase;

  DepositCubit({
    required super.processTransactionUseCase,
    required ProcessWaveDepositUseCase processWaveDepositUseCase,
  }) : _processWaveDepositUseCase = processWaveDepositUseCase;

  @override
  Future<void> process(TransactionRequest request) async {
    if (request is! DepositRequest) {
      emit(const ProcessingError('Type de transaction non supporté'));
      return;
    }

    if (request.providerCode == ProvidersCode.wave) {
      await _processWaveDeposit(request);
      return;
    }

    await super.process(request);
  }

  Future<void> _processWaveDeposit(DepositRequest request) async {
    emit(Processing());

    final result = await _processWaveDepositUseCase.execute(request);

    result.fold(
      (failure) {
        emit(ProcessingError(failure.userMessage));
      },
      (transactionResult) {
        emit(ProcessingSuccess(transactionResult));
      },
    );
  }
}
