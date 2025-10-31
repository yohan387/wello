import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';

/// Metadata about a payment provider including its capabilities
class ProviderMetadata extends Equatable {
  /// Unique provider code (e.g., "OP004" for Wave)
  final String code;

  /// Display name (e.g., "Wave")
  final String displayName;

  /// Provider logo URL
  final String logoUrl;

  /// Transaction types this provider supports
  final Set<TransactionType> capabilities;

  /// Base fees for transactions
  final double fees;

  /// Commission percentage or fixed amount
  final double commission;

  /// Whether commission is a percentage
  final bool usePercentageForCommission;

  /// Whether provider is currently available
  final bool isAvailable;

  /// Phone number prefixes supported by this provider
  final List<String> phoneNumberPrefixes;

  const ProviderMetadata({
    required this.code,
    required this.displayName,
    required this.logoUrl,
    required this.capabilities,
    required this.fees,
    required this.commission,
    required this.usePercentageForCommission,
    required this.isAvailable,
    this.phoneNumberPrefixes = const [],
  });

  /// Check if this provider supports a specific transaction type
  bool supports(TransactionType type) {
    return capabilities.contains(type);
  }

  String get providerFeesLabel {
    if (fees == 0) {
      return 'Gratuit';
    } else if (fees % 1 == 0) {
      return '${fees.toInt()} %';
    } else {
      return '$fees %';
    }
  }

  /// Calculate total cost for a transaction amount
  double calculateTotalCost(int amount) {
    final baseAmount = amount / 100; // Convert from cents
    final feeAmount = fees;
    final commissionAmount = usePercentageForCommission
        ? baseAmount * (commission / 100)
        : commission;

    return baseAmount + feeAmount + commissionAmount;
  }

  /// Check if a phone number is valid for this provider
  bool isValidPhoneNumber(String phoneNumber) {
    if (phoneNumberPrefixes.isEmpty) return true;

    return phoneNumberPrefixes.any((prefix) => phoneNumber.startsWith(prefix));
  }

  @override
  List<Object?> get props => [
    code,
    displayName,
    logoUrl,
    capabilities,
    fees,
    commission,
    usePercentageForCommission,
    isAvailable,
    phoneNumberPrefixes,
  ];

  /// Create from backend API response
  factory ProviderMetadata.fromBackendJson(Map<String, dynamic> json) {
    return ProviderMetadata(
      code: json['code'] as String,
      displayName: json['libelle'] as String,
      logoUrl: json['logo'] as String? ?? '',
      capabilities: _parseCapabilities(json['types_transaction'] as List?),
      fees: (json['frais'] as num?)?.toDouble() ?? 0.0,
      commission: (json['commission'] as num?)?.toDouble() ?? 0.0,
      usePercentageForCommission:
          (json['type_frais'] as String?) == 'pourcentage',
      isAvailable: json['is_available'] as bool? ?? false,
      phoneNumberPrefixes: (json['prefix_tel'] as List?)?.cast<String>() ?? [],
    );
  }

  static Set<TransactionType> _parseCapabilities(List<dynamic>? types) {
    if (types == null) return {};

    return types
        .map((type) {
          switch (type.toString().toLowerCase()) {
            case 'deposit':
            case 'depot':
              return TransactionType.deposit;
            case 'payment':
            case 'paiement':
              return TransactionType.payment;
            case 'transfer':
            case 'transfert':
              return TransactionType.transfer;
            default:
              return null;
          }
        })
        .whereType<TransactionType>()
        .toSet();
  }

  ProviderMetadata copyWith({
    String? code,
    String? displayName,
    String? logoUrl,
    Set<TransactionType>? capabilities,
    double? fees,
    double? commission,
    bool? usePercentageForCommission,
    bool? isAvailable,
    List<String>? phoneNumberPrefixes,
  }) {
    return ProviderMetadata(
      code: code ?? this.code,
      displayName: displayName ?? this.displayName,
      logoUrl: logoUrl ?? this.logoUrl,
      capabilities: capabilities ?? this.capabilities,
      fees: fees ?? this.fees,
      commission: commission ?? this.commission,
      usePercentageForCommission:
          usePercentageForCommission ?? this.usePercentageForCommission,
      isAvailable: isAvailable ?? this.isAvailable,
      phoneNumberPrefixes: phoneNumberPrefixes ?? this.phoneNumberPrefixes,
    );
  }
}
