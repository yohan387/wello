import 'package:get_it/get_it.dart';
import 'package:welloo_sdk/src/features/contacts/data/datasources/contact_local_datasource.dart';
import 'package:welloo_sdk/src/features/contacts/data/datasources/contact_remote_datasource.dart';
import 'package:welloo_sdk/src/features/contacts/data/repo/contact_repository_impl.dart';
import 'package:welloo_sdk/src/features/contacts/domain/repo/contact_repository.dart';
import 'package:welloo_sdk/src/features/contacts/domain/usecases/get_contacts_usecase.dart';
import 'package:welloo_sdk/src/features/contacts/domain/usecases/search_contacts_usecase.dart';
import 'package:welloo_sdk/src/features/contacts/presentation/cubit/contacts_cubit.dart';
import 'package:welloo_sdk/src/features/contacts/views/contact_controller.dart';

/// Contacts feature dependency injection
class ContactsInjection {
  static void init(GetIt sl) {
    // Cubit (Factory - nouvelle instance à chaque fois)
    sl.registerFactory(
      () => ContactsCubit(
        repository: sl<ContactRepository>(),
        getContacts: sl<GetContactsUseCase>(),
        searchContacts: sl<SearchContactsUseCase>(),
      ),
    );

    // UseCases
    sl.registerLazySingleton(
      () => GetContactsUseCase(sl<ContactRepository>()),
    );

    sl.registerLazySingleton(
      () => SearchContactsUseCase(),
    );

    // Data sources
    sl.registerLazySingleton<ContactLocalDataSource>(
      () => ContactLocalDataSource(),
    );

    sl.registerLazySingleton<ContactRemoteDataSource>(
      () => ContactRemoteDataSource(apiClient: sl()),
    );

    // Repository
    sl.registerLazySingleton<ContactRepository>(
      () => ContactRepositoryImpl(
        localDataSource: sl<ContactLocalDataSource>(),
        remoteDataSource: sl<ContactRemoteDataSource>(),
        networkInfo: sl(),
      ),
    );

    // OLD Controller (Keep for backward compatibility during migration)
    sl.registerLazySingleton<ContactController>(
      () => ContactController(
        repository: sl<ContactRepository>(),
        searchContactsUseCase: sl<SearchContactsUseCase>(),
      ),
    );
  }
}
