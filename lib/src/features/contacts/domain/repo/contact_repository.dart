import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';

/// Repository interface for contact operations
abstract class ContactRepository {
  /// Request permission to access contacts
  Future<bool> requestPermission();

  /// Check if permission is granted
  Future<bool> hasPermission();

  /// Fetch all contacts from device
  Future<List<Contact>> getContacts();

  /// Fetch contacts from cache
  Future<List<Contact>> getCachedContacts();

  /// Sync contacts with backend to check Wello user status
  Future<List<Contact>> syncContactsWithBackend(List<Contact> contacts);

  /// Save contacts to cache
  Future<void> cacheContacts(List<Contact> contacts);

  /// Search contacts by name or phone number
  Future<List<Contact>> searchContacts(String query);
}
