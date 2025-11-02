import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';

part 'transaction_processing_state.dart';

/// Cubit pour le traitement des transactions
class TransactionProcessingCubit extends Cubit<TransactionProcessingState> {
  final ProviderRepository _providerRepo;

  TransactionProcessingCubit({
    required ProviderRepository providerRepo,
  })  : _providerRepo = providerRepo,
        super(ProcessingInitial());

  /// Traite la transaction avec les données collectées
  Future<TransactionResult> process(TransactionRequest request) async {
    emit(Processing());

    try {
      log(
        'TransactionProcessingCubit: Processing transaction with ${request.providerCode}',
      );

      // Trouver le service provider
      final provider = _providerRepo.findProviderFor(request);

      if (provider == null) {
        throw Exception(
          'No provider found to handle ${request.runtimeType} for ${request.providerCode}',
        );
      }

      // Traiter la transaction
      final result = await provider.process(request);

      log(
        'TransactionProcessingCubit: Transaction completed with status ${result.status}',
      );
      emit(ProcessingSuccess(result));

      return result;
    } catch (e) {
      log('TransactionProcessingCubit: Transaction failed: $e');
      emit(ProcessingError('Transaction failed: ${e.toString()}'));
      rethrow;
    }
  }

  /// Réinitialiser l'état
  void reset() {
    emit(ProcessingInitial());
    log('TransactionProcessingCubit: Reset');
  }
}
