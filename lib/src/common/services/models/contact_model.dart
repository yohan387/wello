import 'dart:convert';

import 'package:welloo_sdk/src/common/entities/contact.dart';

class ContactModel extends Contact {
  const ContactModel({
    required super.name,
    required super.number,
    required super.providerCode,
  });

  Map<String, dynamic> _toLocaMap() {
    return <String, dynamic>{
      'name': name,
      'number': number,
      'providerCode': providerCode,
    };
  }

  factory ContactModel._fromLocalMap(Map<String, dynamic> map) {
    return ContactModel(
      name: map['name'] as String,
      number: map['number'] as String,
      providerCode: map['providerCode'] as String,
    );
  }

  factory ContactModel.fromContact(Contact contact) {
    return ContactModel(
      name: contact.name,
      number: contact.number,
      providerCode: contact.providerCode,
    );
  }

  Contact toContact() {
    return Contact(name: name, number: number, providerCode: providerCode);
  }

  String toJson() => json.encode(_toLocaMap());

  factory ContactModel.fromJson(String source) =>
      ContactModel._fromLocalMap(json.decode(source) as Map<String, dynamic>);
}
