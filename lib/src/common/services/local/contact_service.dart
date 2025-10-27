import 'package:flutter/foundation.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:welloo_sdk/src/common/constants/constants.dart';
import 'package:welloo_sdk/src/common/errors/error.dart';
import 'package:welloo_sdk/src/common/others/typedefs.dart';

class ContactService {
  Future<void> _askContactPermission() async {
    final isContactsPermissionGranted =
        await FlutterContacts.requestPermission();

    if (!isContactsPermissionGranted) {
      throw const AppLocalStorageException(
        message: "Nous n'avons pas pu accéder aux contacts",
        description: "Permission refusée",
        howToResolveError:
            "Veuillez autoriser l'accès aux contacts dans les paramètres de l'application.",
      );
    }
  }

  Future<List<DeviceContact>> getDeviceContacts() async {
    try {
      await _askContactPermission();
      final response = await FlutterContacts.getContacts(withProperties: true);
      // Use compute to parse contacts in a separate isolate
      return await compute<List<DeviceContact>, List<DeviceContact>>(
        _parseContacts,
        response,
      );
    } catch (e) {
      throw AppLocalStorageException(
        message: "Erreur lors de la récupération des contacts",
        description: e.toString(),
        howToResolveError: "Veuillez réessayer ou contacter le support.",
      );
    }
  }

  static List<DeviceContact> _parseContacts(
    List<DeviceContact> deviceContacts,
  ) {
    List<String> extractValidPhoneNumbers(List<String> numbers) {
      return numbers
          .map((rawNumber) {
            String cleaned = rawNumber.replaceAll(RegExp(r'\D'), '');

            // Retirer l'indicatif pays s'il existe
            for (var criteria in kCriteriaList) {
              final countryCode = criteria.countryCode;
              if (countryCode != null && cleaned.startsWith('00$countryCode')) {
                cleaned = cleaned.substring(('00$countryCode').length);
              } else if (countryCode != null &&
                  cleaned.startsWith(countryCode) &&
                  cleaned.length > criteria.phoneLength) {
                cleaned = cleaned.substring(countryCode.length);
              }
            }

            return cleaned;
          })
          .where((cleaned) {
            for (var criteria in kCriteriaList) {
              if (cleaned.length == criteria.phoneLength &&
                  criteria.phonePrefixes.any(
                    (prefix) => cleaned.startsWith(prefix),
                  )) {
                return true;
              }
            }
            return false;
          })
          .toList();
    }

    return deviceContacts
        .map((contact) {
          final rawNumbers = contact.phones.map((p) => p.number).toList();
          final validNumbers = extractValidPhoneNumbers(rawNumbers);

          final validPhones = validNumbers
              .map((number) => Phone(number))
              .toList();

          return DeviceContact(
            id: contact.id,
            displayName: contact.displayName,
            phones: validPhones,
          );
        })
        .where((deviceContact) => deviceContact.phones.isNotEmpty)
        .toList();
  }
}
