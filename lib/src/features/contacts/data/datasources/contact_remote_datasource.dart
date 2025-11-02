import 'dart:developer';
import 'package:welloo_sdk/src/features/contacts/data/models/contact_model.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';

/// Data source for remote contact operations (backend API)
class ContactRemoteDataSource {
  static const String _baseUrl = 'https://api-main-dev.finapay.net';

  final ApiClient _apiClient;

  ContactRemoteDataSource({required ApiClient apiClient})
    : _apiClient = apiClient;

  /// Check which contacts are Wello users
  Future<List<String>> checkWelloUsers(List<String> phoneNumbers) async {
    try {
      log(
        'ContactRemoteDataSource: Checking ${phoneNumbers.length} phone numbers',
      );

      final url = '$_baseUrl/api/check';
      final response = await _apiClient.post(
        url: url,
        headers: {'Content-Type': 'application/json'},
        body: {'phone': phoneNumbers},
        context: 'checkWelloUsers',
      );

      // API returns { "welloUsers": [...] }
      final welloUsers = response.data['welloUsers'] as List<dynamic>?;
      if (welloUsers == null) {
        log('ContactRemoteDataSource: No welloUsers field in response');
        return [];
      }

      final welloUserNumbers = welloUsers.cast<String>();
      log(
        'ContactRemoteDataSource: Found ${welloUserNumbers.length} Wello users',
      );

      return welloUserNumbers;
    } catch (e, stackTrace) {
      log('ContactRemoteDataSource: Error checking Wello users: $e');
      throw ServerException(
        message: 'Erreur lors de la vérification des contacts Wello',
        error: e,
        stackTrace: stackTrace,
        context: 'ContactRemoteDataSource.checkWelloUsers',
      );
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
