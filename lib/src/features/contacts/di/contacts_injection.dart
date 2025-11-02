import 'package:get_it/get_it.dart';
import 'package:welloo_sdk/src/features/contacts/data/datasources/contact_local_datasource.dart';
import 'package:welloo_sdk/src/features/contacts/data/datasources/contact_remote_datasource.dart';
import 'package:welloo_sdk/src/features/contacts/data/repo/contact_repository_impl.dart';
import 'package:welloo_sdk/src/features/contacts/domain/repo/contact_repository.dart';
import 'package:welloo_sdk/src/features/contacts/domain/usecases/get_contacts_usecase.dart';
import 'package:welloo_sdk/src/features/contacts/domain/usecases/search_contacts_usecase.dart';
import 'package:welloo_sdk/src/features/contacts/presentation/cubit/contacts_cubit.dart';

/// Contacts feature dependency injection
class ContactsInjection {
  static void init(GetIt sl) {
    sl.registerFactory(
      () => ContactsCubit(
        repository: sl<ContactRepository>(),
        getContacts: sl<GetContactsUseCase>(),
        searchContacts: sl<SearchContactsUseCase>(),
      ),
    );

    sl.registerLazySingleton(
      () => GetContactsUseCase(sl<ContactRepository>()),
    );

    sl.registerLazySingleton(
      () => SearchContactsUseCase(),
    );

    sl.registerLazySingleton<ContactLocalDataSource>(
      () => ContactLocalDataSource(),
    );

    sl.registerLazySingleton<ContactRemoteDataSource>(
      () => ContactRemoteDataSource(apiClient: sl()),
    );

    sl.registerLazySingleton<ContactRepository>(
      () => ContactRepositoryImpl(
        localDataSource: sl<ContactLocalDataSource>(),
        remoteDataSource: sl<ContactRemoteDataSource>(),
        networkInfo: sl(),
      ),
    );
  }
}
