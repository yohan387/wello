import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:welloo_sdk/src/controllers/transaction_controller.dart';
import 'package:welloo_sdk/src/views/transaction_flow.dart';

/// Simple amount input step for deposits and payments (single recipient)
class DepositAmountInputStep extends StatefulWidget {
  final TransactionController controller;

  const DepositAmountInputStep({
    super.key,
    required this.controller,
  });

  @override
  State<DepositAmountInputStep> createState() => _DepositAmountInputStepState();
}

class _DepositAmountInputStepState extends State<DepositAmountInputStep> {
  late TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    final amount = widget.controller.amount;
    _textController = TextEditingController(
      text: amount != null ? (amount / 100).toString() : '',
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
          decoration: inputUnderlineDecoration(
            label: 'Montant',
            maxLength: 10,
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (value) {
            if (value.isNotEmpty) {
              final amountInCents = int.parse(value) * 100;
              widget.controller.setAmount(amountInCents);
            } else {
              widget.controller.setAmount(0);
            }
          },
        ),
        const SizedBox(height: 8),
        Text(
          'Saisissez le montant en FCFA',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
