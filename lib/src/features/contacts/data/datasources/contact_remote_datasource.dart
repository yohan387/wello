import 'dart:developer';
import 'package:welloo_sdk/src/features/contacts/data/models/contact_model.dart';

/// Data source for remote contact operations (backend API)
class ContactRemoteDataSource {
  // TODO: Replace with actual backend service when ready
  // final BackendService _backendService;

  // ContactRemoteDataSource(this._backendService);

  /// Check which contacts are Wello users
  /// Currently simulates backend call - returns all as Wello users
  Future<List<String>> checkWelloUsers(List<String> phoneNumbers) async {
    try {
      log(
        'ContactRemoteDataSource: Checking ${phoneNumbers.length} phone numbers',
      );

      // Simulate network latency
      await Future.delayed(const Duration(milliseconds: 300));

      // TODO: Replace with actual API call
      // Example endpoint: POST /contacts/check
      // Body: { "phoneNumbers": [...] }
      // Response: { "welloUsers": [...] }

      // TEMPORARY: Simulate that all numbers are Wello users
      log(
        'ContactRemoteDataSource: All ${phoneNumbers.length} numbers are Wello users (simulated)',
      );

      return phoneNumbers; // All are Wello users for now
    } catch (e) {
      log('ContactRemoteDataSource: Error checking Wello users: $e');
      rethrow;
    }
  }

  /// Sync contacts with backend to update Wello user status
  Future<List<ContactModel>> syncContacts(List<ContactModel> contacts) async {
    try {
      if (contacts.isEmpty) {
        return contacts;
      }

      // Extract phone numbers
      final phoneNumbers = contacts.map((c) => c.phoneNumber).toList();

      // Check which are Wello users
      final welloUserNumbers = await checkWelloUsers(phoneNumbers);

      // Update isWelloUser status
      final syncedContacts = contacts.map((contact) {
        final isWello = welloUserNumbers.contains(contact.phoneNumber);
        return ContactModel(
          phoneNumber: contact.phoneNumber,
          firstName: contact.firstName,
          lastName: contact.lastName,
          isWelloUser: isWello,
          providerCode: contact.providerCode,
        );
      }).toList();

      log('ContactRemoteDataSource: Synced ${syncedContacts.length} contacts');

      return syncedContacts;
    } catch (e) {
      log('ContactRemoteDataSource: Error syncing contacts: $e');
      rethrow;
    }
  }
}

/* TODO: When backend endpoint is ready, replace the mock implementation with:

import 'package:welloo_sdk/src/infrastructure/backend_service.dart';

class ContactRemoteDataSource {
  final BackendService _backendService;

  ContactRemoteDataSource(this._backendService);

  Future<List<String>> checkWelloUsers(List<String> phoneNumbers) async {
    try {
      final response = await _backendService.post(
        '/contacts/check',
        body: {'phoneNumbers': phoneNumbers},
      );

      return List<String>.from(response['welloUsers'] ?? []);
    } catch (e) {
      log('ContactRemoteDataSource: Error checking Wello users: $e');
      rethrow;
    }
  }
}
*/
