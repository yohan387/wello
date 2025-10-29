import 'dart:convert';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';

/// Model layer for Contact with JSON serialization
class ContactModel extends Contact {
  const ContactModel({
    required super.phoneNumber,
    required super.firstName,
    required super.lastName,
    super.isWelloUser,
    super.providerCode,
  });

  /// Create from entity
  factory ContactModel.fromEntity(Contact contact) {
    return ContactModel(
      phoneNumber: contact.phoneNumber,
      firstName: contact.firstName,
      lastName: contact.lastName,
      isWelloUser: contact.isWelloUser,
      providerCode: contact.providerCode,
    );
  }

  /// Create from JSON
  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      phoneNumber: json['phoneNumber'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      isWelloUser: json['isWelloUser'] as bool? ?? false,
      providerCode: json['providerCode'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'phoneNumber': phoneNumber,
      'firstName': firstName,
      'lastName': lastName,
      'isWelloUser': isWelloUser,
      'providerCode': providerCode,
    };
  }

  /// Convert to entity
  Contact toEntity() {
    return Contact(
      phoneNumber: phoneNumber,
      firstName: firstName,
      lastName: lastName,
      isWelloUser: isWelloUser,
      providerCode: providerCode,
    );
  }

  /// Encode list to JSON string
  static String encodeList(List<ContactModel> contacts) {
    final jsonList = contacts.map((c) => c.toJson()).toList();
    return jsonEncode(jsonList);
  }

  /// Decode list from JSON string
  static List<ContactModel> decodeList(String jsonString) {
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => ContactModel.fromJson(json)).toList();
  }
}
