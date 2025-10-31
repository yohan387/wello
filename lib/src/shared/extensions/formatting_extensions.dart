/// Extensions for formatting amounts and phone numbers
library;

/// Extension for formatting amounts (in cents) to FCFA with spaces
extension AmountFormatting on int {
  /// Formats amount in cents to FCFA with spaces (e.g., 100000 cents -> "1 000")
  ///
  /// Examples:
  /// - 100000 cents (1000 FCFA) -> "1 000"
  /// - 10000000 cents (100000 FCFA) -> "100 000"
  /// - 100000000 cents (1000000 FCFA) -> "1 000 000"
  String formatAmount() {
    // Convert from cents to FCFA
    final amountInFcfa = this ~/ 100;

    // Convert to string and add spaces every 3 digits from right
    final amountStr = amountInFcfa.toString();
    final buffer = StringBuffer();

    for (int i = 0; i < amountStr.length; i++) {
      if (i > 0 && (amountStr.length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(amountStr[i]);
    }

    return buffer.toString();
  }

  /// Formats amount in cents to FCFA with spaces, including decimal part if needed
  ///
  /// Examples:
  /// - 150050 cents (1500.50 FCFA) -> "1 500.50"
  /// - 100000 cents (1000 FCFA) -> "1 000"
  String formatAmountWithDecimals() {
    final amountInFcfa = this / 100;
    final isWholeNumber = amountInFcfa == amountInFcfa.truncateToDouble();

    if (isWholeNumber) {
      return formatAmount();
    }

    // Format with decimals
    final wholePart = amountInFcfa.truncate();
    final decimalPart = ((amountInFcfa - wholePart) * 100).round();

    return '${(wholePart * 100).formatAmount()}.${decimalPart.toString().padLeft(2, '0')}';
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
    // Remove any existing spaces or special characters
    final cleaned = replaceAll(RegExp(r'[^\d]'), '');

    if (cleaned.isEmpty) return '';

    final buffer = StringBuffer();

    // Format: xx xx xx xx xx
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
      // Format as integer
      final wholePart = truncate();
      return (wholePart * 100).formatAmount();
    }

    // Format with decimals
    final wholePart = truncate();
    final decimalPart = ((this - wholePart) * 100).round();

    final formattedWhole = (wholePart * 100).formatAmount();
    return '$formattedWhole.${decimalPart.toString().padLeft(2, '0')}';
  }
}
