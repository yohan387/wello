class ProviderMetaData {
  final String? id;
  final String name;
  final String displayName;
  final String? logoUrl;
  final num? commission;
  final bool usePercentageForCommission;
  final num? fees;
  final bool isAvailable;
  final List<String> phoneNumberPrefixes;

  const ProviderMetaData({
    this.id,
    required this.name,
    required this.displayName,
    this.logoUrl,
    this.commission,
    this.usePercentageForCommission = true,
    this.fees,
    required this.isAvailable,
    this.phoneNumberPrefixes = const [],
  });
}
