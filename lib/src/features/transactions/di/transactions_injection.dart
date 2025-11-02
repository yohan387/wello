import 'package:get_it/get_it.dart';
import 'package:welloo_sdk/src/features/transactions/domain/usecases/process_wave_deposit_usecase.dart';
import 'package:welloo_sdk/src/features/transactions/controllers/deposit_controller.dart';
import 'package:welloo_sdk/src/features/providers/services/wave_provider_service.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';

/// Transactions feature dependency injection
class TransactionsInjection {
  static void init(GetIt sl) {
    // Use cases
    sl.registerLazySingleton<ProcessWaveDepositUseCase>(
      () => ProcessWaveDepositUseCase(
        waveService: sl<WaveProviderService>(),
      ),
    );

    // Controllers
    // Note: Controllers are typically registered as factories (not singletons)
    // because they hold state and should be created fresh for each transaction flow
    sl.registerFactory<DepositController>(
      () => DepositController(
        providerRepo: sl<ProviderRepository>(),
        processWaveDepositUseCase: sl<ProcessWaveDepositUseCase>(),
      ),
    );
  }
}
