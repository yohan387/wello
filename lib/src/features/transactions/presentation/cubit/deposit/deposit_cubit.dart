import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_processing/transaction_processing_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/usecases/process_wave_deposit_usecase.dart';
import 'package:welloo_sdk/src/features/transactions/domain/usecases/check_wave_deposit_status_usecase.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';

class DepositCubit extends TransactionProcessingCubit {
  final ProcessWaveDepositUseCase _processWaveDepositUseCase;
  final CheckWaveDepositStatusUseCase _checkWaveDepositStatusUseCase;

  DepositCubit({
    required super.processTransactionUseCase,
    required ProcessWaveDepositUseCase processWaveDepositUseCase,
    required CheckWaveDepositStatusUseCase checkWaveDepositStatusUseCase,
  })  : _processWaveDepositUseCase = processWaveDepositUseCase,
        _checkWaveDepositStatusUseCase = checkWaveDepositStatusUseCase;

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

    // 1. Initier le dépôt et lancer l'app Wave
    final initResult = await _processWaveDepositUseCase.execute(request);

    await initResult.fold(
      (failure) async {
        emit(ProcessingError(failure.userMessage));
      },
      (transactionResult) async {
        // Si le statut est inProgress, lancer automatiquement le polling
        if (transactionResult.status == TransactionStatus.inProgress) {
          // L'app Wave a été lancée, maintenant on commence le polling
          final statusResult = await _checkWaveDepositStatusUseCase.execute(
            transactionResult.transactionId,
          );

          statusResult.fold(
            (failure) {
              // Si le polling échoue, retourner inProgress avec l'ID
              // pour que l'utilisateur puisse fermer et récupérer l'ID
              emit(ProcessingSuccess(transactionResult));
            },
            (finalResult) {
              // Le polling a réussi, afficher le résultat final
              emit(ProcessingSuccess(finalResult));
            },
          );
        } else {
          // Statut final déjà reçu
          emit(ProcessingSuccess(transactionResult));
        }
      },
    );
  }
}
