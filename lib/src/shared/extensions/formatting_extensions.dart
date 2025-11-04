/// Extensions for formatting amounts and phone numbers
library;

/// Extension for formatting amounts in FCFA with spaces
extension AmountFormatting on int {
  /// Formats amount in FCFA with spaces (e.g., 1000 -> "1 000")
  ///
  /// Examples:
  /// - 1000 FCFA -> "1 000"
  /// - 100000 FCFA -> "100 000"
  /// - 1000000 FCFA -> "1 000 000"
  String formatAmount() {
    final amountStr = toString();
    final buffer = StringBuffer();

    for (int i = 0; i < amountStr.length; i++) {
      if (i > 0 && (amountStr.length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(amountStr[i]);
    }

    return buffer.toString();
  }

  /// Formats amount in FCFA with spaces (no decimals for int)
  ///
  /// Examples:
  /// - 1500 FCFA -> "1 500"
  /// - 1000 FCFA -> "1 000"
  String formatAmountWithDecimals() {
    return formatAmount();
  }
}

/// Extension for formatting phone numbers
extension PhoneNumberFormatting on String {
  /// Formats phone number with spaces (e.g., "77123456789" -> "77 12 34 56 789")
  ///
  /// Examples:
  /// - "771234567" -> "77 12 34 567"
  /// - "7712345678" -> "77 12 34 56 78"
  /// - "77123456789" -> "77 12 34 56 789"
  String formatPhoneNumber() {
    final cleaned = replaceAll(RegExp(r'[^\d]'), '');

    if (cleaned.isEmpty) return '';

    final buffer = StringBuffer();

    for (int i = 0; i < cleaned.length; i++) {
      if (i > 0 && i % 2 == 0) {
        buffer.write(' ');
      }
      buffer.write(cleaned[i]);
    }

    return buffer.toString();
  }

  /// Removes formatting from phone number (strips spaces and special chars)
  ///
  /// Example: "77 12 34 56 78" -> "7712345678"
  String unformatPhoneNumber() {
    return replaceAll(RegExp(r'[^\d]'), '');
  }
}

/// Extension for formatting doubles (FCFA amounts)
extension DoubleAmountFormatting on double {
  /// Formats double amount to FCFA with spaces
  ///
  /// Examples:
  /// - 1000.0 -> "1 000"
  /// - 100000.50 -> "100 000.50"
  String formatAmount() {
    final isWholeNumber = this == truncateToDouble();

    if (isWholeNumber) {
      final wholePart = truncate();
      return wholePart.formatAmount();
    }

    final wholePart = truncate();
    final decimalPart = ((this - wholePart) * 100).round();

    final formattedWhole = wholePart.formatAmount();
    return '$formattedWhole.${decimalPart.toString().padLeft(2, '0')}';
  }
}
