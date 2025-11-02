import 'package:equatable/equatable.dart';

/// Wallet entity - Simplified for V2
class Wallet extends Equatable {
  final String id;           // Wallet ID from backend
  final String telephone;    // Phone number (used for transactions)
  final double solde;        // Balance in XOF

  const Wallet({
    required this.id,
    required this.telephone,
    required this.solde,
  });

  @override
  List<Object?> get props => [id, telephone, solde];

  /// Create Wallet from JSON
  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['id'] as String,
      telephone: json['telephone'] as String,
      solde: (json['balance'] as num).toDouble(), // API returns 'balance'
    );
  }

  /// Convert Wallet to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'telephone': telephone,
      'balance': solde,
    };
  }

  /// Create a copy with updated fields
  Wallet copyWith({
    String? id,
    String? telephone,
    double? solde,
  }) {
    return Wallet(
      id: id ?? this.id,
      telephone: telephone ?? this.telephone,
      solde: solde ?? this.solde,
    );
  }
}
