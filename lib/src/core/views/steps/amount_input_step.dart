import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:welloo_sdk/src/core/controllers/transaction_controller.dart';

class AmountInputStep extends StatefulWidget {
  final TransactionController controller;

  const AmountInputStep({
    super.key,
    required this.controller,
  });

  @override
  State<AmountInputStep> createState() => _AmountInputStepState();
}

class _AmountInputStepState extends State<AmountInputStep> {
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
    final provider = widget.controller.selectedProvider;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _textController,
          decoration: const InputDecoration(
            labelText: 'Amount',
            hintText: 'Enter amount in FCFA',
            prefixIcon: Icon(Icons.attach_money),
            border: OutlineInputBorder(),
            suffixText: 'FCFA',
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          onChanged: (value) {
            if (value.isNotEmpty) {
              final amountInCents = int.parse(value) * 100;
              widget.controller.setAmount(amountInCents);
            }
          },
        ),
        const SizedBox(height: 16),
        if (provider != null && widget.controller.amount != null) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Transaction Summary',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildSummaryRow(
                    'Amount',
                    '${widget.controller.amount! / 100} FCFA',
                  ),
                  _buildSummaryRow('Fees', '${provider.fees} FCFA'),
                  _buildSummaryRow(
                    'Commission',
                    provider.usePercentageForCommission
                        ? '${provider.commission}%'
                        : '${provider.commission} FCFA',
                  ),
                  const Divider(),
                  _buildSummaryRow(
                    'Total',
                    '${provider.calculateTotalCost(widget.controller.amount!).toStringAsFixed(2)} FCFA',
                    isBold: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
