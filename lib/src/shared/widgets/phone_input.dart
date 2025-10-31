import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_flow.dart';
import 'package:welloo_sdk/src/shared/constants/transaction_limits.dart';

/// Reusable phone input widget
/// Handles phone number input with automatic formatting and validation
class PhoneInput extends StatefulWidget {
  final String label;
  final String? hint;
  final String? initialValue;
  final ValueChanged<String> onChanged;
  final int maxLength;
  final String? helperText;

  const PhoneInput({
    super.key,
    this.label = 'Numéro de téléphone',
    this.hint,
    this.initialValue,
    required this.onChanged,
    this.maxLength = 14,
    this.helperText,
  });

  @override
  State<PhoneInput> createState() => _PhoneInputState();
}

class _PhoneInputState extends State<PhoneInput> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();

    // Format initial phone number with spaces if provided
    String initialText = '';
    if (widget.initialValue != null && widget.initialValue!.isNotEmpty) {
      initialText = _formatPhoneForDisplay(widget.initialValue!);
    }

    _controller = TextEditingController(text: initialText);
  }

  /// Format phone number for display with spaces (e.g., 7712345678 -> "77 12 34 56 78")
  String _formatPhoneForDisplay(String phoneNumber) {
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    final buffer = StringBuffer();
    final length = cleaned.length;

    for (int i = 0; i < length; i++) {
      if (i > 0 && i % 2 == 0) {
        buffer.write(' ');
      }
      buffer.write(cleaned[i]);
    }

    return buffer.toString();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        TextFormField(
          controller: _controller,
          decoration: inputOutlineDecoration(
            label: widget.label,
            maxLength: widget.maxLength,
          ),
          keyboardType: TextInputType.phone,
          inputFormatters: [
            _PhoneNumberInputFormatter(maxLength: PHONE_NUMBER_LENGTH),
          ],
          onChanged: (value) {
            if (value.isNotEmpty) {
              // Remove spaces before passing to callback
              final cleanValue = value.replaceAll(' ', '');
              widget.onChanged(cleanValue);
            } else {
              widget.onChanged('');
            }
          },
          style: const TextStyle(fontSize: 16),
        ),
        if (widget.helperText != null) ...[
          const SizedBox(height: 12),
          Text(
            widget.helperText!,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ],
    );
  }
}

/// Custom TextInputFormatter to format phone number with spaces and limit length
class _PhoneNumberInputFormatter extends TextInputFormatter {
  final int maxLength;

  _PhoneNumberInputFormatter({required this.maxLength});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Allow empty field
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Remove all non-digit characters
    final digitsOnly = newValue.text.replaceAll(RegExp(r'[^\d]'), '');

    if (digitsOnly.isEmpty) {
      return const TextEditingValue();
    }

    // Check against max length
    if (digitsOnly.length > maxLength) {
      return oldValue;
    }

    // Format with spaces: 7712345678 -> 77 12 34 56 78
    final formatted = _formatWithSpaces(digitsOnly);

    // Calculate new cursor position
    final oldSpaceCount = oldValue.text.split('').where((c) => c == ' ').length;
    final newSpaceCount = formatted.split('').where((c) => c == ' ').length;

    // Adjust cursor position based on spaces added/removed
    var newOffset =
        newValue.selection.baseOffset + (newSpaceCount - oldSpaceCount);

    // Make sure cursor position is valid
    if (newOffset < 0) newOffset = 0;
    if (newOffset > formatted.length) newOffset = formatted.length;

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: newOffset),
    );
  }

  /// Format phone number with spaces every 2 digits
  String _formatWithSpaces(String digits) {
    final buffer = StringBuffer();
    final length = digits.length;

    for (int i = 0; i < length; i++) {
      if (i > 0 && i % 2 == 0) {
        buffer.write(' ');
      }
      buffer.write(digits[i]);
    }

    return buffer.toString();
  }
}
