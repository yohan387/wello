import 'package:get_it/get_it.dart';
import 'package:welloo_sdk/src/features/transactions/domain/usecases/process_wave_deposit_usecase.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/providers/providers_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_flow/transaction_flow_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_processing/transaction_processing_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/deposit/deposit_cubit.dart';
import 'package:welloo_sdk/src/features/providers/services/wave_provider_service.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';

/// Transactions feature dependency injection
class TransactionsInjection {
  static void init(GetIt sl) {
    // Cubits (Factory - nouvelle instance à chaque fois)
    // Note: Les Cubits sont enregistrés en tant que factories car ils contiennent
    // un état et doivent être créés à nouveau pour chaque flux de transaction

    // ProvidersCubit - gère le chargement des providers
    sl.registerFactoryParam<ProvidersCubit, TransactionType, void>(
      (transactionType, _) => ProvidersCubit(
        providerRepo: sl<ProviderRepository>(),
        transactionType: transactionType,
      ),
    );

    // TransactionFlowCubit - state holder pour les données du flux
    sl.registerFactoryParam<TransactionFlowCubit, TransactionType, Wallet?>(
      (transactionType, wallet) => TransactionFlowCubit(
        transactionType: transactionType,
        senderWallet: wallet,
      ),
    );

    // TransactionProcessingCubit - gère le traitement des transactions
    sl.registerFactory<TransactionProcessingCubit>(
      () => TransactionProcessingCubit(
        providerRepo: sl<ProviderRepository>(),
      ),
    );

    // DepositCubit
    sl.registerFactory<DepositCubit>(
      () => DepositCubit(
        providerRepo: sl<ProviderRepository>(),
        processWaveDepositUseCase: sl<ProcessWaveDepositUseCase>(),
      ),
    );

    // Note: MultiTransferCubit nécessite des paramètres runtime spécifiques,
    // il est créé directement dans le code avec MultiTransferCubit(...)

    // Use cases
    sl.registerLazySingleton<ProcessWaveDepositUseCase>(
      () => ProcessWaveDepositUseCase(
        waveService: sl<WaveProviderService>(),
      ),
    );
  }
}
