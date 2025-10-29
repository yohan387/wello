import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_flow.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';

/// Reusable amount input widget for transactions
/// Handles amount input in FCFA with automatic conversion to cents
class AmountInput extends StatefulWidget {
  final String label;
  final String? helperText;
  final int? initialAmount;
  final ValueChanged<int> onChanged;
  final int? maxLength;

  const AmountInput({
    super.key,
    this.label = 'Montant',
    this.helperText,
    this.initialAmount,
    required this.onChanged,
    this.maxLength = 10,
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _controller,
          decoration: inputOutlineDecoration(
            label: widget.label,
            maxLength: widget.maxLength,
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (value) {
            if (value.isNotEmpty) {
              final amountInCents = int.parse(value) * 100;
              widget.onChanged(amountInCents);
            } else {
              widget.onChanged(0);
            }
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
