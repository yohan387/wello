import 'package:welloo_sdk/src/features/contacts/domain/repo/contact_repository.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';

/// Use case for fetching contacts
class GetContactsUseCase {
  final ContactRepository _repository;

  GetContactsUseCase(this._repository);

  /// Execute: Fetch contacts from cache first, then sync with device and backend
  Future<List<Contact>> execute({bool forceRefresh = false}) async {
    try {
      // If not forcing refresh, try to get cached contacts first
      if (!forceRefresh) {
        final cachedContacts = await _repository.getCachedContacts();
        if (cachedContacts.isNotEmpty) {
          return cachedContacts;
        }
      }

      // Check permission
      final hasPermission = await _repository.hasPermission();
      if (!hasPermission) {
        throw Exception('Contact permission not granted');
      }

      // Fetch from device
      final contacts = await _repository.getContacts();

      // Sync with backend to check Wello status
      final syncedContacts = await _repository.syncContactsWithBackend(
        contacts,
      );

      // Cache the synced contacts
      await _repository.cacheContacts(syncedContacts);

      return syncedContacts;
    } catch (e) {
      rethrow;
    }
  }
}
