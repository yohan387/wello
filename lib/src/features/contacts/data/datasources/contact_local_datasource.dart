import 'dart:developer';
import 'package:flutter_contacts/flutter_contacts.dart' as fc;
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:welloo_sdk/src/features/contacts/data/models/contact_model.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/phone_criteria.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';

/// Data source for local contact operations
class ContactLocalDataSource {
  static const String _cacheKey = 'cached_contacts';

  /// Request permission to access contacts
  Future<bool> requestPermission() async {
    try {
      final status = await Permission.contacts.request();
      return status.isGranted;
    } catch (e) {
      log('ContactLocalDataSource: Error requesting permission: $e');
      return false;
    }
  }

  /// Check if permission is granted
  Future<bool> hasPermission() async {
    try {
      final status = await Permission.contacts.status;
      return status.isGranted;
    } catch (e) {
      log('ContactLocalDataSource: Error checking permission: $e');
      return false;
    }
  }

  /// Fetch all contacts from device with phone number validation
  Future<List<ContactModel>> getContactsFromDevice() async {
    try {
      // Check permission first
      if (!await hasPermission()) {
        throw Exception('Contact permission not granted');
      }

      // Fetch all contacts from device
      final deviceContacts = await fc.FlutterContacts.getContacts(
        withProperties: true,
        withPhoto: false,
      );

      log(
        'ContactLocalDataSource: Fetched ${deviceContacts.length} contacts from device',
      );

      // Convert to ContactModel with validation
      final List<ContactModel> validContacts = [];

      for (final contact in deviceContacts) {
        // Process each phone number for this contact
        for (final phone in contact.phones) {
          final normalizedPhone = _normalizePhoneNumber(phone.number);

          // Validate phone number against criteria
          if (_isValidPhoneNumber(normalizedPhone)) {
            validContacts.add(
              ContactModel(
                phoneNumber: normalizedPhone,
                firstName: contact.name.first,
                lastName: contact.name.last,
                isWelloUser: false, // Will be updated by backend sync
              ),
            );
          }
        }
      }

      // Remove duplicates by phone number
      final uniqueContacts = _removeDuplicates(validContacts);

      log(
        'ContactLocalDataSource: ${uniqueContacts.length} valid unique contacts',
      );

      return uniqueContacts;
    } catch (e) {
      log('ContactLocalDataSource: Error fetching contacts: $e');
      rethrow;
    }
  }

  /// Normalize phone number (remove spaces, dashes, parentheses and country code)
  String _normalizePhoneNumber(String phone) {
    // Remove all non-digit characters (spaces, dashes, parentheses, etc.)
    String cleaned = phone.replaceAll(RegExp(r'\D'), '');

    // Remove country code if present (e.g., 00225 or 225)
    for (var criteria in kCriteriaList) {
      final countryCode = criteria.countryCode;

      if (countryCode != null) {
        // Remove 00 + country code (e.g., 00225)
        if (cleaned.startsWith('00$countryCode')) {
          cleaned = cleaned.substring(('00$countryCode').length);
          break;
        }
        // Remove country code only if number is longer than expected
        else if (cleaned.startsWith(countryCode) &&
            cleaned.length > criteria.phoneLength) {
          cleaned = cleaned.substring(countryCode.length);
          break;
        }
      }
    }

    return cleaned;
  }

  /// Validate phone number against kCriteriaList
  bool _isValidPhoneNumber(String phoneNumber) {
    for (final PhoneCriteria criteria in kCriteriaList) {
      // Check if phone matches the expected length
      if (phoneNumber.length == criteria.phoneLength) {
        // Check if it starts with any of the valid prefixes
        final matchesPrefix = criteria.phonePrefixes.any(
          (prefix) => phoneNumber.startsWith(prefix),
        );

        if (matchesPrefix) {
          return true;
        }
      }
    }

    return false;
  }

  /// Remove duplicate contacts by phone number
  List<ContactModel> _removeDuplicates(List<ContactModel> contacts) {
    final Map<String, ContactModel> uniqueMap = {};

    for (final contact in contacts) {
      // Keep first occurrence of each phone number
      if (!uniqueMap.containsKey(contact.phoneNumber)) {
        uniqueMap[contact.phoneNumber] = contact;
      }
    }

    return uniqueMap.values.toList();
  }

  /// Get cached contacts from SharedPreferences
  Future<List<ContactModel>> getCachedContacts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString(_cacheKey);

      if (cachedJson == null || cachedJson.isEmpty) {
        return [];
      }

      final contacts = ContactModel.decodeList(cachedJson);
      log('ContactLocalDataSource: Loaded ${contacts.length} cached contacts');

      return contacts;
    } catch (e) {
      log('ContactLocalDataSource: Error loading cached contacts: $e');
      return [];
    }
  }

  /// Save contacts to cache
  Future<void> cacheContacts(List<ContactModel> contacts) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = ContactModel.encodeList(contacts);

      await prefs.setString(_cacheKey, jsonString);
      log('ContactLocalDataSource: Cached ${contacts.length} contacts');
    } catch (e) {
      log('ContactLocalDataSource: Error caching contacts: $e');
      rethrow;
    }
  }

  /// Clear cached contacts
  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cacheKey);
      log('ContactLocalDataSource: Cache cleared');
    } catch (e) {
      log('ContactLocalDataSource: Error clearing cache: $e');
    }
  }
}
