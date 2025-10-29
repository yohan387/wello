class PhoneCriteria {
  final String? countryCode; // e.g., '225'
  final List<String> phonePrefixes; // e.g., ['01', '05', '07']
  final int phoneLength; // e.g., 10

  PhoneCriteria({
    this.countryCode,
    required this.phonePrefixes,
    required this.phoneLength,
  });
}
