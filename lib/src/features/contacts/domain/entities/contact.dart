import 'package:equatable/equatable.dart';

class Contact extends Equatable {
  final String phoneNumber; // Identifiant unique
  final String firstName;
  final String lastName;
  final bool isWelloUser; // Statut: inscrit sur Wello ou pas
  final String? providerCode;

  const Contact({
    required this.phoneNumber,
    required this.firstName,
    required this.lastName,
    this.isWelloUser = false,
    this.providerCode,
  });

  /// Nom complet pour l'affichage
  String get displayName => '$firstName $lastName'.trim();

  /// Initiales pour l'avatar
  String get initials {
    final first = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final last = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    return '$first$last';
  }

  Contact copyWith({
    String? phoneNumber,
    String? firstName,
    String? lastName,
    bool? isWelloUser,
    String? providerCode,
  }) {
    return Contact(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      isWelloUser: isWelloUser ?? this.isWelloUser,
      providerCode: providerCode ?? this.providerCode,
    );
  }

  @override
  List<Object?> get props => [
    phoneNumber,
    firstName,
    lastName,
    isWelloUser,
    providerCode,
  ];
}
