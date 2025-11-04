import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';

part 'transaction_processing_state.dart';

class TransactionProcessingCubit extends Cubit<TransactionProcessingState> {
  final ProviderRepository _providerRepo;

  TransactionProcessingCubit({required ProviderRepository providerRepo})
    : _providerRepo = providerRepo,
      super(ProcessingInitial());

  Future<void> process(TransactionRequest request) async {
    emit(Processing());

    final provider = _providerRepo.findProviderFor(request);

    if (provider == null) {
      emit(const ProcessingError('Service momentanément indisponible'));
      return;
    }

    final result = await provider.process(request);
    log('🔍 DEBUG TransactionProcessing - Résultat: $result');

    emit(ProcessingSuccess(result));
  }

  void reset() {
    emit(ProcessingInitial());
  }
}
