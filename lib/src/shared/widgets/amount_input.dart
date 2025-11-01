import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_flow.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/shared/constants/transaction_limits.dart';

/// Reusable amount input widget for transactions
/// Handles amount input in FCFA with automatic conversion to cents
class AmountInput extends StatefulWidget {
  final String label;
  final String? helperText;
  final int? initialAmount;
  final ValueChanged<int> onChanged;
  final int? maxLength;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final VoidCallback? onFieldSubmitted;

  const AmountInput({
    super.key,
    this.label = 'Montant',
    this.helperText,
    this.initialAmount,
    required this.onChanged,
    this.maxLength = 10,
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  @override
  State<AmountInput> createState() => _AmountInputState();
}

class _AmountInputState extends State<AmountInput> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();

    // Format initial amount with spaces if provided
    String initialText = '';
    if (widget.initialAmount != null) {
      final amountInFcfa = widget.initialAmount! ~/ 100;
      initialText = _formatAmountForDisplay(amountInFcfa);
    }

    _controller = TextEditingController(text: initialText);
  }

  @override
  void didUpdateWidget(AmountInput oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Update text controller if initialAmount changed from outside
    if (widget.initialAmount != oldWidget.initialAmount) {
      String newText = '';
      if (widget.initialAmount != null) {
        final amountInFcfa = widget.initialAmount! ~/ 100;
        newText = _formatAmountForDisplay(amountInFcfa);
      }

      // Only update if text actually changed to avoid cursor jumping
      if (_controller.text != newText) {
        _controller.text = newText;
      }
    }
  }

  /// Format amount for display with spaces (e.g., 1000000 -> "1 000 000")
  String _formatAmountForDisplay(int amount) {
    final amountStr = amount.toString();
    final buffer = StringBuffer();
    final length = amountStr.length;

    for (int i = 0; i < length; i++) {
      if (i > 0 && (length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(amountStr[i]);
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
          focusNode: widget.focusNode,
          decoration: inputOutlineDecoration(
            label: widget.label,
            maxLength: widget.maxLength,
          ),
          keyboardType: TextInputType.number,
          textInputAction: widget.textInputAction ?? TextInputAction.done,
          inputFormatters: [
            _AmountInputFormatter(maxAmount: MAX_TRANSACTION_AMOUNT_FCFA),
          ],
          onChanged: (value) {
            if (value.isNotEmpty) {
              // Remove spaces before converting to number
              final cleanValue = value.replaceAll(' ', '');
              if (cleanValue.isNotEmpty) {
                final amountInCents = int.parse(cleanValue) * 100;
                widget.onChanged(amountInCents);
              } else {
                widget.onChanged(0);
              }
            } else {
              widget.onChanged(0);
            }
          },
          onFieldSubmitted: (_) {
            widget.onFieldSubmitted?.call();
          },
          style: const TextStyle(fontSize: 16),
        ),
        if (widget.helperText != null) ...[
          const SizedBox(height: 8),
          Text(
            widget.helperText!,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ],
    );
  }
}

/// Custom TextInputFormatter to format amount with spaces and limit to max
class _AmountInputFormatter extends TextInputFormatter {
  final int maxAmount;

  _AmountInputFormatter({required this.maxAmount});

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

    // Parse and check against max
    final amount = int.tryParse(digitsOnly);
    if (amount == null || amount > maxAmount) {
      return oldValue;
    }

    // Format with spaces: 1000000 -> 1 000 000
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

  /// Format number string with spaces every 3 digits
  String _formatWithSpaces(String digits) {
    final buffer = StringBuffer();
    final length = digits.length;

    for (int i = 0; i < length; i++) {
      if (i > 0 && (length - i) % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(digits[i]);
    }

    return buffer.toString();
  }
}

InputDecoration inputOutlineDecoration({
  required String label,
  int? maxLength,
}) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: AppColors.main, fontSize: 14),
    fillColor: Colors.white,
    filled: true,
    border: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
    ),
    enabledBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      borderSide: BorderSide(color: AppColors.transparent),
    ),
    focusedBorder: const OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      borderSide: BorderSide(color: AppColors.second, width: 2),
    ),
    counterText: maxLength != null ? '' : null,
  );
}
