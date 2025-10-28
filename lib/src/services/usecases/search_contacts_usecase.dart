import 'package:welloo_sdk/src/services/contact_repository.dart';
import 'package:welloo_sdk/src/shared/entities/contact.dart';

/// Use case for searching contacts
class SearchContactsUseCase {
  final ContactRepository _repository;

  SearchContactsUseCase(this._repository);

  /// Execute: Search contacts by query
  Future<List<Contact>> execute(String query, List<Contact> allContacts) async {
    if (query.isEmpty) {
      return allContacts;
    }

    final lowerQuery = query.toLowerCase();

    return allContacts.where((contact) {
      final displayName = contact.displayName.toLowerCase();
      final phoneNumber = contact.phoneNumber.toLowerCase();

      return displayName.contains(lowerQuery) || phoneNumber.contains(lowerQuery);
    }).toList();
  }
}
