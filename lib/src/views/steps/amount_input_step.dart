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
  late TextEditingController _sameAmountController;
  final Map<String, TextEditingController> _contactControllers = {};

  // Mode selection: true = same amount for all, false = individual amounts
  bool _sameAmountForAll = true;

  @override
  void initState() {
    super.initState();
    final amount = widget.controller.amount;
    _textController = TextEditingController(
      text: amount != null ? (amount / 100).toString() : '',
    );

    _sameAmountController = TextEditingController(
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
    _sameAmountController.dispose();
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
          // Mode selector
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightBlue.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.second.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mode de saisie',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildModeOption(
                        title: 'Même montant',
                        subtitle: 'Pour tous les destinataires',
                        icon: Icons.currency_exchange,
                        isSelected: _sameAmountForAll,
                        onTap: () {
                          setState(() {
                            _sameAmountForAll = true;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildModeOption(
                        title: 'Montants individuels',
                        subtitle: 'Par destinataire',
                        icon: Icons.person_pin,
                        isSelected: !_sameAmountForAll,
                        onTap: () {
                          setState(() {
                            _sameAmountForAll = false;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Same amount for all mode
          if (_sameAmountForAll) ...[
            Text(
              'Montant à envoyer à chaque destinataire',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _sameAmountController,
              decoration: InputDecoration(
                labelText: 'Montant',
                hintText: 'Entrez le montant en FCFA',
                prefixIcon: const Icon(Icons.attach_money),
                border: const OutlineInputBorder(),
                suffixText: 'FCFA',
                helperText: 'Ce montant sera envoyé à chacun des ${widget.controller.selectedContacts.length} destinataires',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (value) {
                if (value.isNotEmpty) {
                  final amountInCents = int.parse(value) * 100;
                  // Set same amount for all contacts
                  for (final contact in widget.controller.selectedContacts) {
                    widget.controller.setContactAmount(
                      contact.phoneNumber,
                      amountInCents,
                    );
                  }
                  setState(() {}); // Refresh to update summary
                } else {
                  // Clear all amounts
                  for (final contact in widget.controller.selectedContacts) {
                    widget.controller.setContactAmount(contact.phoneNumber, 0);
                  }
                  setState(() {});
                }
              },
            ),
            const SizedBox(height: 16),
            // Show list of contacts receiving the same amount
            _buildContactsListPreview(),
            const SizedBox(height: 16),
            if (provider != null && _sameAmountController.text.isNotEmpty) ...[
              _buildMultipleTransactionSummary(provider),
            ],
          ],

          // Individual amounts mode
          if (!_sameAmountForAll) ...[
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
      ],
    );
  }

  Widget _buildModeOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.second : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.second : Colors.grey.shade300,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.second.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : AppColors.second,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.grey[800],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: isSelected ? Colors.white.withOpacity(0.9) : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactsListPreview() {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.people,
                  color: AppColors.second,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Destinataires (${widget.controller.selectedContacts.length})',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.controller.selectedContacts.map((contact) {
                return Chip(
                  avatar: CircleAvatar(
                    backgroundColor: AppColors.second,
                    child: Text(
                      contact.initials,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  label: Text(
                    contact.displayName,
                    style: const TextStyle(fontSize: 12),
                  ),
                  deleteIcon: const Icon(Icons.close, size: 18),
                  onDeleted: () {
                    setState(() {
                      widget.controller.removeContact(contact);
                      // Clear the same amount field if no contacts left
                      if (widget.controller.selectedContacts.isEmpty) {
                        _sameAmountController.clear();
                      }
                    });
                  },
                  backgroundColor: AppColors.lightBlue,
                );
              }).toList(),
            ),
          ],
        ),
      ),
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
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  color: Colors.red,
                  iconSize: 20,
                  tooltip: 'Retirer ce destinataire',
                  onPressed: () {
                    setState(() {
                      widget.controller.removeContact(contact);
                      // Dispose of the controller for this contact
                      _contactControllers[contact.phoneNumber]?.dispose();
                      _contactControllers.remove(contact.phoneNumber);
                    });
                  },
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
