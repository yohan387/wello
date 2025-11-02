import 'package:welloo_sdk/src/features/contacts/data/datasources/contact_local_datasource.dart';
import 'package:welloo_sdk/src/features/contacts/data/datasources/contact_remote_datasource.dart';
import 'package:welloo_sdk/src/features/contacts/data/models/contact_model.dart';
import 'package:welloo_sdk/src/features/contacts/domain/repo/contact_repository.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/shared/network/network_info.dart';
import 'package:welloo_sdk/src/shared/repository/base_repository_mixin.dart';
import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';

/// Implementation of ContactRepository
class ContactRepositoryImpl with BaseRepositoryMixin implements ContactRepository {
  final ContactLocalDataSource _localDataSource;
  final ContactRemoteDataSource _remoteDataSource;

  @override
  final INetworkInfo networkInfo;

  ContactRepositoryImpl({
    required ContactLocalDataSource localDataSource,
    required ContactRemoteDataSource remoteDataSource,
    required this.networkInfo,
  }) : _localDataSource = localDataSource,
       _remoteDataSource = remoteDataSource;

  @override
  ResultFuture<bool> requestPermission() {
    return executeWithFailureHandling(() async {
      return await _localDataSource.requestPermission();
    });
  }

  @override
  ResultFuture<bool> hasPermission() {
    return executeWithFailureHandling(() async {
      return await _localDataSource.hasPermission();
    });
  }

  @override
  ResultFuture<List<Contact>> getContacts() {
    return executeWithFailureHandling(() async {
      final contactModels = await _localDataSource.getContactsFromDevice();
      return contactModels.map((model) => model.toEntity()).toList();
    });
  }

  @override
  ResultFuture<List<Contact>> getCachedContacts() {
    return executeWithFailureHandling(() async {
      final contactModels = await _localDataSource.getCachedContacts();
      return contactModels.map((model) => model.toEntity()).toList();
    });
  }

  @override
  ResultFuture<List<Contact>> syncContactsWithBackend(List<Contact> contacts) {
    return executeWithConnectionCheck(() async {
      // Convert entities to models
      final contactModels = contacts
          .map((contact) => ContactModel.fromEntity(contact))
          .toList();

      // Sync with backend
      final syncedModels = await _remoteDataSource.syncContacts(contactModels);

      // Convert back to entities
      return syncedModels.map((model) => model.toEntity()).toList();
    });
  }

  @override
  ResultVoid cacheContacts(List<Contact> contacts) {
    return executeWithFailureHandling(() async {
      final contactModels = contacts
          .map((contact) => ContactModel.fromEntity(contact))
          .toList();

      await _localDataSource.cacheContacts(contactModels);
    });
  }

  @override
  ResultFuture<List<Contact>> searchContacts(String query) {
    return executeWithFailureHandling(() async {
      // Get cached contacts
      final cachedContacts = await getCachedContacts();

      // If getting cached contacts failed, return empty list
      return cachedContacts.fold(
        (failure) => <Contact>[],
        (contacts) {
          if (query.isEmpty) {
            return contacts;
          }

          final lowerQuery = query.toLowerCase();

          return contacts.where((contact) {
            final displayName = contact.displayName.toLowerCase();
            final phoneNumber = contact.phoneNumber.toLowerCase();

            return displayName.contains(lowerQuery) ||
                phoneNumber.contains(lowerQuery);
          }).toList();
        },
      );
    });
  }
}
