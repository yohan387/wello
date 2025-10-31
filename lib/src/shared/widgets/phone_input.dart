import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_flow.dart';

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
    _controller = TextEditingController(text: widget.initialValue);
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
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          onChanged: widget.onChanged,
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
