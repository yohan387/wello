extension Formatter on String {
  String capitalizeFirstLetters() {
    return split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : word[0].toUpperCase() + word.substring(1).toLowerCase(),
        )
        .join(' ');
  }

  String formatAsAmount() {
    // Remove all non-digit characters
    String digits = replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '';
    // Parse to int and format with spaces as thousand separator
    final number = int.parse(digits);
    final buffer = StringBuffer();
    final str = number.toString();
    for (int i = 0; i < str.length; i++) {
      int position = str.length - i;
      buffer.write(str[i]);
      if (position > 1 && position % 3 == 1) {
        buffer.write(' ');
      }
    }
    return buffer.toString();
  }

  /// Formats a numeric string as a phone number grouped by two digits (e.g., "6789123456" -> "67 89 12 34 56").
  String formatPhoneNumber() {
    // Remove all non-digit characters
    String digits = replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '';
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 2 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  String maskPhone() {
    if (length <= 4) return this; // trop court pour masquer

    final lastFour = substring(length - 4);
    return '...$lastFour';
  }
}
