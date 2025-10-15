class ProviderMetaData {
  final String? id;
  final String name;
  final String displayName;
  final String? logoUrl;
  final num? commission;
  final num? fees;
  final bool? isAvailable;

  const ProviderMetaData({
    this.id,
    required this.name,
    required this.displayName,
    this.logoUrl,
    this.commission,
    this.fees,
    this.isAvailable,
  });
}
