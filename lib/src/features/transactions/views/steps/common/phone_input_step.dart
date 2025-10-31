import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_controller.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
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
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: PhoneInput(
        label: label,
        hint: hint,
        helperText: hint,
        initialValue: controller.phoneNumber,
        onChanged: (value) => controller.setPhoneNumber(value),
      ),
    );
  }
}
