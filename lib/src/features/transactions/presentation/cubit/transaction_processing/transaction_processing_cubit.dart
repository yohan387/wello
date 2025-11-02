import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';

part 'transaction_processing_state.dart';

class TransactionProcessingCubit extends Cubit<TransactionProcessingState> {
  final ProviderRepository _providerRepo;

  TransactionProcessingCubit({
    required ProviderRepository providerRepo,
  })  : _providerRepo = providerRepo,
        super(ProcessingInitial());

  Future<TransactionResult> process(TransactionRequest request) async {
    emit(Processing());

    try {
      final provider = _providerRepo.findProviderFor(request);

      if (provider == null) {
        throw Exception(
          'No provider found to handle ${request.runtimeType} for ${request.providerCode}',
        );
      }

      final result = await provider.process(request);

      emit(ProcessingSuccess(result));

      return result;
    } catch (e) {
      emit(ProcessingError('Transaction failed: ${e.toString()}'));
      rethrow;
    }
  }

  void reset() {
    emit(ProcessingInitial());
  }
}
