import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_controller.dart';
import 'package:welloo_sdk/src/shared/widgets/amount_input.dart';

/// Simple amount input step for deposits and payments (single recipient)
class DepositAmountInputStep extends StatelessWidget {
  final TransactionController controller;

  const DepositAmountInputStep({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AmountInput(
      label: 'Montant',
      helperText: 'Saisissez le montant en FCFA',
      initialAmount: controller.amount,
      onChanged: (amountInCents) => controller.setAmount(amountInCents),
    );
  }
}
