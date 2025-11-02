import 'package:dartz/dartz.dart';
import 'package:welloo_sdk/src/features/contacts/domain/repo/contact_repository.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';
import 'package:welloo_sdk/src/shared/errors/app_failures.dart';

/// Use case for fetching contacts
class GetContactsUseCase {
  final ContactRepository _repository;

  GetContactsUseCase(this._repository);

  /// Execute: Fetch contacts from cache first, then sync with device and backend
  ResultFuture<List<Contact>> execute({bool forceRefresh = false}) async {
    if (!forceRefresh) {
      final cachedResult = await _repository.getCachedContacts();

      final hasContacts = cachedResult.fold(
        (failure) => false,
        (contacts) => contacts.isNotEmpty,
      );

      if (hasContacts) {
        return cachedResult;
      }
    }

    final permissionResult = await _repository.hasPermission();

    final hasPermission = permissionResult.fold(
      (failure) => false,
      (granted) => granted,
    );

    if (!hasPermission) {
      final requestResult = await _repository.requestPermission();
      final granted = requestResult.fold(
        (failure) => false,
        (granted) => granted,
      );

      if (!granted) {
        return requestResult.fold(
          (failure) => Left(failure),
          (_) => const Left(UnknownFailure()),
        );
      }
    }

    final contactsResult = await _repository.getContacts();

    return contactsResult.fold(
      (failure) => Left(failure),
      (contacts) async {
        final syncResult = await _repository.syncContactsWithBackend(contacts);

        return syncResult.fold(
          (failure) {
            _repository.cacheContacts(contacts);
            return Right(contacts);
          },
          (syncedContacts) {
            _repository.cacheContacts(syncedContacts);
            return Right(syncedContacts);
          },
        );
      },
    );
  }
}
