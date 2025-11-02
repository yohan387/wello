import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';

/// Client entity - Simplified for V2
class Client extends Equatable {
  final String nom;          // Last name
  final String prenoms;      // First names
  final bool isKycOk;        // KYC validation status
  final Wallet wallet;       // Client's wallet

  const Client({
    required this.nom,
    required this.prenoms,
    required this.isKycOk,
    required this.wallet,
  });

  @override
  List<Object?> get props => [nom, prenoms, isKycOk, wallet];

  /// Full name helper
  String get fullName => "$prenoms $nom";

  /// Create Client from JSON (backend response)
  factory Client.fromJson(Map<String, dynamic> json) {
    final walletData = json['wallet'] as Map<String, dynamic>;
    final clientData = walletData['client'] as Map<String, dynamic>;

    return Client(
      nom: clientData['nom'] as String,
      prenoms: clientData['prenoms'] as String,
      isKycOk: (clientData['statusKyc']?['libelle'] as String?) == 'OK',
      wallet: Wallet.fromJson(walletData),
    );
  }

  /// Convert Client to JSON (for storage)
  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'prenoms': prenoms,
      'isKycOk': isKycOk,
      'wallet': wallet.toJson(),
    };
  }

  /// Create a copy with updated fields
  Client copyWith({
    String? nom,
    String? prenoms,
    bool? isKycOk,
    Wallet? wallet,
  }) {
    return Client(
      nom: nom ?? this.nom,
      prenoms: prenoms ?? this.prenoms,
      isKycOk: isKycOk ?? this.isKycOk,
      wallet: wallet ?? this.wallet,
    );
  }
}
