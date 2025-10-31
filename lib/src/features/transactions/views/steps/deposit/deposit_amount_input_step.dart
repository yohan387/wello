import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_controller.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/shared/widgets/amount_input.dart';

/// Simple amount input step for deposits and payments (single recipient)
class DepositAmountInputStep extends StatelessWidget {
  final TransactionController controller;

  const DepositAmountInputStep({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: AmountInput(
        label: 'Montant',
        helperText: 'Saisissez le montant en FCFA',
        initialAmount: controller.amount,
        onChanged: (amountInCents) => controller.setAmount(amountInCents),
      ),
    );
  }
}
