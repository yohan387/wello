import 'package:get_it/get_it.dart';
import 'package:welloo_sdk/src/features/transactions/domain/usecases/process_wave_deposit_usecase.dart';
import 'package:welloo_sdk/src/features/transactions/domain/usecases/check_wave_deposit_status_usecase.dart';
import 'package:welloo_sdk/src/features/transactions/domain/usecases/process_transaction_usecase.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/providers/providers_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_flow/transaction_flow_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_processing/transaction_processing_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/deposit/deposit_cubit.dart';
import 'package:welloo_sdk/src/features/providers/services/wave_provider_service.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/config/polling_config.dart';

class TransactionsInjection {
  static void init(GetIt sl) {
    sl.registerFactoryParam<ProvidersCubit, TransactionType, void>(
      (transactionType, _) => ProvidersCubit(
        providerRepo: sl<ProviderRepository>(),
        transactionType: transactionType,
      ),
    );

    sl.registerFactoryParam<TransactionFlowCubit, TransactionType, Wallet?>(
      (transactionType, wallet) => TransactionFlowCubit(
        transactionType: transactionType,
        senderWallet: wallet,
      ),
    );

    sl.registerFactory<TransactionProcessingCubit>(
      () => TransactionProcessingCubit(
        processTransactionUseCase: sl<ProcessTransactionUseCase>(),
      ),
    );

    sl.registerFactory<DepositCubit>(
      () => DepositCubit(
        processTransactionUseCase: sl<ProcessTransactionUseCase>(),
        processWaveDepositUseCase: sl<ProcessWaveDepositUseCase>(),
        checkWaveDepositStatusUseCase: sl<CheckWaveDepositStatusUseCase>(),
      ),
    );

    // Use Cases
    sl.registerLazySingleton<ProcessTransactionUseCase>(
      () => ProcessTransactionUseCase(
        providerRepo: sl<ProviderRepository>(),
        pollingConfig: PollingConfig.welloConfig, // Config par défaut pour Wello
      ),
    );

    sl.registerLazySingleton<ProcessWaveDepositUseCase>(
      () => ProcessWaveDepositUseCase(
        waveService: sl<WaveProviderService>(),
      ),
    );

    sl.registerLazySingleton<CheckWaveDepositStatusUseCase>(
      () => CheckWaveDepositStatusUseCase(
        waveService: sl<WaveProviderService>(),
        pollingConfig: PollingConfig.waveConfig,
      ),
    );
  }
}
