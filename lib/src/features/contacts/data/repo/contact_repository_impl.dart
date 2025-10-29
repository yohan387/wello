import 'dart:developer';
import 'package:welloo_sdk/src/features/contacts/data/datasources/contact_local_datasource.dart';
import 'package:welloo_sdk/src/features/contacts/data/datasources/contact_remote_datasource.dart';
import 'package:welloo_sdk/src/features/contacts/data/models/contact_model.dart';
import 'package:welloo_sdk/src/features/contacts/domain/repo/contact_repository.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';

/// Implementation of ContactRepository
class ContactRepositoryImpl implements ContactRepository {
  final ContactLocalDataSource _localDataSource;
  final ContactRemoteDataSource _remoteDataSource;

  ContactRepositoryImpl({
    required ContactLocalDataSource localDataSource,
    required ContactRemoteDataSource remoteDataSource,
  }) : _localDataSource = localDataSource,
       _remoteDataSource = remoteDataSource;

  @override
  Future<bool> requestPermission() async {
    try {
      return await _localDataSource.requestPermission();
    } catch (e) {
      log('ContactRepositoryImpl: Error requesting permission: $e');
      return false;
    }
  }

  @override
  Future<bool> hasPermission() async {
    try {
      return await _localDataSource.hasPermission();
    } catch (e) {
      log('ContactRepositoryImpl: Error checking permission: $e');
      return false;
    }
  }

  @override
  Future<List<Contact>> getContacts() async {
    try {
      final contactModels = await _localDataSource.getContactsFromDevice();
      return contactModels.map((model) => model.toEntity()).toList();
    } catch (e) {
      log('ContactRepositoryImpl: Error getting contacts: $e');
      rethrow;
    }
  }

  @override
  Future<List<Contact>> getCachedContacts() async {
    try {
      final contactModels = await _localDataSource.getCachedContacts();
      return contactModels.map((model) => model.toEntity()).toList();
    } catch (e) {
      log('ContactRepositoryImpl: Error getting cached contacts: $e');
      return [];
    }
  }

  @override
  Future<List<Contact>> syncContactsWithBackend(List<Contact> contacts) async {
    try {
      // Convert entities to models
      final contactModels = contacts
          .map((contact) => ContactModel.fromEntity(contact))
          .toList();

      // Sync with backend
      final syncedModels = await _remoteDataSource.syncContacts(contactModels);

      // Convert back to entities
      return syncedModels.map((model) => model.toEntity()).toList();
    } catch (e) {
      log('ContactRepositoryImpl: Error syncing contacts: $e');
      // Return original contacts if sync fails
      return contacts;
    }
  }

  @override
  Future<void> cacheContacts(List<Contact> contacts) async {
    try {
      final contactModels = contacts
          .map((contact) => ContactModel.fromEntity(contact))
          .toList();

      await _localDataSource.cacheContacts(contactModels);
    } catch (e) {
      log('ContactRepositoryImpl: Error caching contacts: $e');
    }
  }

  @override
  Future<List<Contact>> searchContacts(String query) async {
    try {
      // Get cached contacts
      final cachedContacts = await getCachedContacts();

      if (query.isEmpty) {
        return cachedContacts;
      }

      final lowerQuery = query.toLowerCase();

      return cachedContacts.where((contact) {
        final displayName = contact.displayName.toLowerCase();
        final phoneNumber = contact.phoneNumber.toLowerCase();

        return displayName.contains(lowerQuery) ||
            phoneNumber.contains(lowerQuery);
      }).toList();
    } catch (e) {
      log('ContactRepositoryImpl: Error searching contacts: $e');
      return [];
    }
  }
}
