import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_controller.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_flow.dart';

class PhoneInputStep extends StatefulWidget {
  final TransactionController controller;
  final String label;
  final String hint;

  const PhoneInputStep({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
  });

  @override
  State<PhoneInputStep> createState() => _PhoneInputStepState();
}

class _PhoneInputStepState extends State<PhoneInputStep> {
  late TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.controller.phoneNumber,
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _textController,
          decoration: inputOutlineDecoration(
            label: widget.label,
            maxLength: 14,
          ),
          // decoration: InputDecoration(
          //   labelText: widget.label,
          //   hintText: widget.hint,
          //   prefixIcon: const Icon(Icons.phone),
          //   border: const OutlineInputBorder(),
          // ),
          keyboardType: TextInputType.phone,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          onChanged: (value) {
            widget.controller.setPhoneNumber(value);
          },
        ),
      ],
    );
  }
}
