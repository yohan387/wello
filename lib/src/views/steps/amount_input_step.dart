import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:welloo_sdk/src/controllers/transaction_controller.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/shared/entities/contact.dart';

class AmountInputStep extends StatefulWidget {
  final TransactionController controller;

  const AmountInputStep({super.key, required this.controller});

  @override
  State<AmountInputStep> createState() => _AmountInputStepState();
}

class _AmountInputStepState extends State<AmountInputStep> {
  late TextEditingController _textController;
  final Map<String, TextEditingController> _contactControllers = {};

  @override
  void initState() {
    super.initState();
    final amount = widget.controller.amount;
    _textController = TextEditingController(
      text: amount != null ? (amount / 100).toString() : '',
    );

    // Initialize controllers for each contact
    for (final contact in widget.controller.selectedContacts) {
      final existingAmount = widget.controller.getContactAmount(contact.phoneNumber);
      _contactControllers[contact.phoneNumber] = TextEditingController(
        text: existingAmount != null ? (existingAmount / 100).toString() : '',
      );
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    for (final controller in _contactControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.controller.selectedProvider;
    final hasMultipleContacts = widget.controller.selectedContacts.length > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Show single amount field if no contacts or single contact
        if (!hasMultipleContacts) ...[
          TextField(
            controller: _textController,
            decoration: const InputDecoration(
              labelText: 'Montant',
              hintText: 'Entrez le montant en FCFA',
              prefixIcon: Icon(Icons.attach_money),
              border: OutlineInputBorder(),
              suffixText: 'FCFA',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (value) {
              if (value.isNotEmpty) {
                final amountInCents = int.parse(value) * 100;
                widget.controller.setAmount(amountInCents);
              }
            },
          ),
          const SizedBox(height: 16),
          if (provider != null && widget.controller.amount != null) ...[
            _buildSingleTransactionSummary(provider),
          ],
        ],

        // Show amount field for each contact if multiple contacts
        if (hasMultipleContacts) ...[
          Text(
            'Saisissez le montant pour chaque destinataire',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.controller.selectedContacts.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final contact = widget.controller.selectedContacts[index];
              return _buildContactAmountCard(contact);
            },
          ),
          const SizedBox(height: 16),
          if (provider != null && widget.controller.allContactsHaveAmounts()) ...[
            _buildMultipleTransactionSummary(provider),
          ],
        ],
      ],
    );
  }

  Widget _buildContactAmountCard(Contact contact) {
    // Get or create controller for this contact
    if (!_contactControllers.containsKey(contact.phoneNumber)) {
      final existingAmount = widget.controller.getContactAmount(contact.phoneNumber);
      _contactControllers[contact.phoneNumber] = TextEditingController(
        text: existingAmount != null ? (existingAmount / 100).toString() : '',
      );
    }
    final controller = _contactControllers[contact.phoneNumber]!;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.second,
                  child: Text(
                    contact.initials,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contact.displayName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        contact.phoneNumber,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Montant',
                hintText: 'Entrez le montant',
                prefixIcon: Icon(Icons.attach_money, size: 20),
                border: OutlineInputBorder(),
                suffixText: 'FCFA',
                isDense: true,
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (value) {
                if (value.isNotEmpty) {
                  final amountInCents = int.parse(value) * 100;
                  widget.controller.setContactAmount(
                    contact.phoneNumber,
                    amountInCents,
                  );
                  setState(() {}); // Refresh to update summary
                } else {
                  widget.controller.setContactAmount(contact.phoneNumber, 0);
                  setState(() {});
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSingleTransactionSummary(provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Résumé de la transaction',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Montant',
              '${widget.controller.amount! / 100} FCFA',
            ),
            _buildSummaryRow('Frais', '${provider.fees} FCFA'),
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
    );
  }

  Widget _buildMultipleTransactionSummary(provider) {
    // Calculate total amount for all contacts
    int totalAmount = 0;
    for (final contact in widget.controller.selectedContacts) {
      final amount = widget.controller.getContactAmount(contact.phoneNumber);
      if (amount != null) {
        totalAmount += amount;
      }
    }

    return Card(
      color: AppColors.lightBlue,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Résumé global',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.second,
              ),
            ),
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Nombre de destinataires',
              '${widget.controller.selectedContacts.length}',
            ),
            _buildSummaryRow(
              'Montant total',
              '${totalAmount / 100} FCFA',
            ),
            _buildSummaryRow(
              'Frais (par transaction)',
              '${provider.fees} FCFA',
            ),
            const Divider(),
            _buildSummaryRow(
              'Total estimé',
              '${((totalAmount / 100) + (provider.fees * widget.controller.selectedContacts.length)).toStringAsFixed(2)} FCFA',
              isBold: true,
            ),
            const SizedBox(height: 8),
            Text(
              'Note: Les frais seront appliqués pour chaque transaction',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[700],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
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
