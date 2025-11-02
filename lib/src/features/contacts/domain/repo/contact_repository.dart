import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';

/// Repository interface for contact operations
abstract class ContactRepository {
  /// Request permission to access contacts
  ResultFuture<bool> requestPermission();

  /// Check if permission is granted
  ResultFuture<bool> hasPermission();

  /// Fetch all contacts from device
  ResultFuture<List<Contact>> getContacts();

  /// Fetch contacts from cache
  ResultFuture<List<Contact>> getCachedContacts();

  /// Sync contacts with backend to check Wello user status
  ResultFuture<List<Contact>> syncContactsWithBackend(List<Contact> contacts);

  /// Save contacts to cache
  ResultVoid cacheContacts(List<Contact> contacts);

  /// Search contacts by name or phone number
  ResultFuture<List<Contact>> searchContacts(String query);
}
