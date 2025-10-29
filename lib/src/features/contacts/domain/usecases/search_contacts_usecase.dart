import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';

/// Use case for searching contacts
class SearchContactsUseCase {
  SearchContactsUseCase();

  /// Execute: Search contacts by query
  List<Contact> execute({
    required String query,
    required List<Contact> allContacts,
  }) {
    if (query.isEmpty) {
      return allContacts;
    }

    final lowerQuery = query.toLowerCase();

    return allContacts.where((contact) {
      final displayName = contact.displayName.toLowerCase();
      final phoneNumber = contact.phoneNumber.toLowerCase();

      return displayName.contains(lowerQuery) ||
          phoneNumber.contains(lowerQuery);
    }).toList();
  }
}
