import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_controller.dart';
import 'package:welloo_sdk/src/shared/widgets/phone_input.dart';

class PhoneInputStep extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return PhoneInput(
      label: label,
      hint: hint,
      initialValue: controller.phoneNumber,
      onChanged: (value) => controller.setPhoneNumber(value),
    );
  }
}
