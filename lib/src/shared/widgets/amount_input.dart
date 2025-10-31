import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_flow.dart';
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
    _controller = TextEditingController(
      text: widget.initialAmount != null
          ? (widget.initialAmount! / 100).toString()
          : '',
    );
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
            FilteringTextInputFormatter.digitsOnly,
            _MaxAmountInputFormatter(maxAmount: MAX_TRANSACTION_AMOUNT_FCFA),
          ],
          onChanged: (value) {
            if (value.isNotEmpty) {
              final amountInCents = int.parse(value) * 100;
              widget.onChanged(amountInCents);
            } else {
              widget.onChanged(0);
            }
          },
          onFieldSubmitted: (_) {
            widget.onFieldSubmitted?.call();
          },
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

/// Custom TextInputFormatter to limit amount input to a maximum value
class _MaxAmountInputFormatter extends TextInputFormatter {
  final int maxAmount;

  _MaxAmountInputFormatter({required this.maxAmount});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    final newAmount = int.tryParse(newValue.text);

    if (newAmount == null) {
      return oldValue;
    }

    // If new amount exceeds max, keep the old value
    if (newAmount > maxAmount) {
      return oldValue;
    }

    return newValue;
  }
}
