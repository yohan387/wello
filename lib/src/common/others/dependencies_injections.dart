import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welloo_sdk/src/common/others/connection_checker.dart';
import 'package:welloo_sdk/src/common/repositories/common_repo.dart';
import 'package:welloo_sdk/src/common/services/backend_service.dart';
import 'package:welloo_sdk/src/common/services/local/local_data_source.dart';
import 'package:welloo_sdk/src/features/deposit/data/providers/_deposit_service_factory.dart';
import 'package:welloo_sdk/src/features/deposit/data/repo/deposit_repo.dart';
import 'package:welloo_sdk/src/features/deposit/ui/states/get_deposit_providers_cubit.dart';

final sl = GetIt.instance;

class Dependencies {
  static void init() {
    _initCommonDependencies();
    _initDepositDependencies();
  }

  static void _initDepositDependencies() {
    sl
      ..registerSingleton<IWelloBackendService>(WelloBackendService())
      ..registerSingleton(
        DepositServiceFactory(backendService: sl<IWelloBackendService>()),
      )
      ..registerSingleton<IDepositRepo>(
        DepositRepo(
          backendService: sl<IWelloBackendService>(),
          providerServiceFactory: sl(),
        ),
      )
      ..registerFactory(() => GetDepositProvidersCubit(sl<IDepositRepo>()));
  }

  static void _initCommonDependencies() {
    // External packages
    sl
      ..registerSingleton<SharedPreferences>(sl<SharedPreferences>())
      ..registerSingleton(Connectivity())
      // Services
      ..registerSingleton<IConnectionChecker>(
        ConnectionChecker(sl<Connectivity>()),
      )
      ..registerSingleton<ILocaDataSource>(
        LocaDataSource(sl<SharedPreferences>()),
      )
      // Repositories
      ..registerSingleton<ICommonRepo>(
        CommonRepo(
          connectionChecker: sl<IConnectionChecker>(),
          remoteDataSource: sl<IWelloBackendService>(),
          locaDataSource: sl<ILocaDataSource>(),
        ),
      );
  }
}
