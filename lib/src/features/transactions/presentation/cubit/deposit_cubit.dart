import 'dart:developer';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/transactions/domain/usecases/process_wave_deposit_usecase.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';

/// Cubit spécialisé pour les transactions de dépôt
///
/// Étend TransactionCubit avec une logique spécifique aux dépôts,
/// particulièrement pour les dépôts Wave qui nécessitent le lancement de l'app et du polling.
class DepositCubit extends TransactionCubit {
  final ProcessWaveDepositUseCase _processWaveDepositUseCase;

  DepositCubit({
    required ProviderRepository providerRepo,
    required ProcessWaveDepositUseCase processWaveDepositUseCase,
    Wallet? senderWallet,
  })  : _processWaveDepositUseCase = processWaveDepositUseCase,
        super(
          providerRepo: providerRepo,
          transactionType: TransactionType.deposit,
          senderWallet: senderWallet,
        );

  /// Traite une transaction de dépôt
  ///
  /// Cette méthode gère à la fois les dépôts standard et les dépôts Wave
  /// (qui nécessitent le lancement de l'app et du polling).
  @override
  Future<TransactionResult> process(TransactionRequest request) async {
    if (request is! DepositRequest) {
      throw ArgumentError(
        'DepositCubit can only process DepositRequest, got ${request.runtimeType}',
      );
    }

    // Vérifier si c'est un dépôt Wave
    if (request.providerCode == ProvidersCode.wave) {
      return _processWaveDeposit(request);
    }

    // Pour les autres providers, utiliser le flux standard
    return super.process(request);
  }

  /// Traite un dépôt Wave avec lancement de l'app et polling
  Future<TransactionResult> _processWaveDeposit(DepositRequest request) async {
    // Définir l'état de traitement
    emit(TransactionProcessing());

    log('DepositCubit: Processing Wave deposit for ${request.amount}');

    try {
      final result = await _processWaveDepositUseCase.execute(request);

      return result.fold(
        (failure) {
          log('DepositCubit: Wave deposit failed: ${failure.userMessage}');
          emit(TransactionError(failure.userMessage));
          throw Exception(failure.userMessage);
        },
        (transactionResult) {
          log('DepositCubit: Wave deposit completed with status ${transactionResult.status}');
          emit(TransactionSuccess(transactionResult));
          return transactionResult;
        },
      );
    } catch (e) {
      log('DepositCubit: Wave deposit error: $e');
      // L'état d'erreur est déjà défini dans la branche gauche du fold
      rethrow;
    }
  }
}
