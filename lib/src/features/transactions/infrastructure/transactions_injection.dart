import 'package:get_it/get_it.dart';

/// Transactions feature dependency injection
class TransactionsInjection {
  static void init(GetIt sl) {
    // Currently no dependencies for transactions feature
    // Add transaction services, repositories, or data sources here as needed

    // Example for future use:
    // sl.registerLazySingleton<TransactionRepository>(
    //   () => TransactionRepositoryImpl(
    //     dataSource: sl<TransactionDataSource>(),
    //   ),
    // );
  }
}
