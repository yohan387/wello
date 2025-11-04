import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/usecases/process_transaction_usecase.dart';

part 'transaction_processing_state.dart';

class TransactionProcessingCubit extends Cubit<TransactionProcessingState> {
  final ProcessTransactionUseCase _processTransactionUseCase;

  TransactionProcessingCubit({
    required ProcessTransactionUseCase processTransactionUseCase,
  }) : _processTransactionUseCase = processTransactionUseCase,
       super(ProcessingInitial());

  Future<void> process(TransactionRequest request) async {
    emit(Processing());

    final result = await _processTransactionUseCase.execute(request);

    result.fold(
      (failure) {
        log('🔍 DEBUG TransactionProcessing - Erreur: ${failure.userMessage}');
        emit(ProcessingError(failure.userMessage));
      },
      (transactionResult) {
        log('🔍 DEBUG TransactionProcessing - Résultat: $transactionResult');
        emit(ProcessingSuccess(transactionResult));
      },
    );
  }

  void reset() {
    emit(ProcessingInitial());
  }
}
