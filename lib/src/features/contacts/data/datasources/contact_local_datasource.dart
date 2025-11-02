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
      return false;
    }
  }

  /// Check if permission is granted
  Future<bool> hasPermission() async {
    try {
      final status = await Permission.contacts.status;
      return status.isGranted;
    } catch (e) {
      return false;
    }
  }

  /// Fetch all contacts from device with phone number validation
  Future<List<ContactModel>> getContactsFromDevice() async {
    try {
      if (!await hasPermission()) {
        throw Exception('Contact permission not granted');
      }

      final deviceContacts = await fc.FlutterContacts.getContacts(
        withProperties: true,
        withPhoto: false,
      );

      final List<ContactModel> validContacts = [];

      for (final contact in deviceContacts) {
        for (final phone in contact.phones) {
          final normalizedPhone = _normalizePhoneNumber(phone.number);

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

      final uniqueContacts = _removeDuplicates(validContacts);

      return uniqueContacts;
    } catch (e) {
      rethrow;
    }
  }

  /// Normalize phone number (remove spaces, dashes, parentheses and country code)
  String _normalizePhoneNumber(String phone) {
    String cleaned = phone.replaceAll(RegExp(r'\D'), '');

    for (var criteria in kCriteriaList) {
      final countryCode = criteria.countryCode;

      if (countryCode != null) {
        if (cleaned.startsWith('00$countryCode')) {
          cleaned = cleaned.substring(('00$countryCode').length);
          break;
        }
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
      if (phoneNumber.length == criteria.phoneLength) {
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

      return contacts;
    } catch (e) {
      return [];
    }
  }

  /// Save contacts to cache
  Future<void> cacheContacts(List<ContactModel> contacts) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = ContactModel.encodeList(contacts);

      await prefs.setString(_cacheKey, jsonString);
    } catch (e) {
      rethrow;
    }
  }

  /// Clear cached contacts
  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cacheKey);
    } catch (e) {
    }
  }
}
