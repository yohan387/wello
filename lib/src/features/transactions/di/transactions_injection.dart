import 'package:get_it/get_it.dart';
import 'package:welloo_sdk/src/features/transactions/domain/usecases/process_wave_deposit_usecase.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/deposit_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/controllers/deposit_controller.dart';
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

    // TransactionCubit générique - nécessite des paramètres runtime
    sl.registerFactoryParam<TransactionCubit, TransactionType, Wallet?>(
      (transactionType, wallet) => TransactionCubit(
        providerRepo: sl<ProviderRepository>(),
        transactionType: transactionType,
        senderWallet: wallet,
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

    // OLD Controllers (Keep for backward compatibility during migration)
    sl.registerFactory<DepositController>(
      () => DepositController(
        providerRepo: sl<ProviderRepository>(),
        processWaveDepositUseCase: sl<ProcessWaveDepositUseCase>(),
      ),
    );
  }
}
