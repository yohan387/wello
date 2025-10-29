import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_controller.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_flow.dart';

/// Amount input step for transfers (supports multiple recipients with individual amounts)
class TransferAmountInputStep extends StatefulWidget {
  final TransactionController controller;

  const TransferAmountInputStep({super.key, required this.controller});

  @override
  State<TransferAmountInputStep> createState() =>
      _TransferAmountInputStepState();
}

class _TransferAmountInputStepState extends State<TransferAmountInputStep> {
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
      final existingAmount = widget.controller.getContactAmount(
        contact.phoneNumber,
      );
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
    final hasMultipleContacts = widget.controller.selectedContacts.length > 1;

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Show single amount field if single contact
          if (!hasMultipleContacts) ...[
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
              'Saisissez le montant à envoyer en FCFA',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],

          // Show amount field for each contact if multiple contacts
          if (hasMultipleContacts) ...[
            // Mode selector
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.lightBlue.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.second.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildModeOption(
                          title: 'Même\nmontant',
                          subtitle: 'Pour tous',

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
                          title: 'Montants\nindividuels',
                          subtitle: 'Par bénéficiaire',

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
                'Montant à envoyer à chaque bénéficiaire',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _sameAmountController,
                decoration: inputUnderlineDecoration(
                  label: 'Montant',
                  maxLength: 10,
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
                      widget.controller.setContactAmount(
                        contact.phoneNumber,
                        0,
                      );
                    }
                    setState(() {});
                  }
                },
              ),
              const SizedBox(height: 8),
              Text(
                'Ce montant sera envoyé à chacun des ${widget.controller.selectedContacts.length} bénéficiaires',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              // Show list of contacts receiving the same amount
              _buildContactsListPreview(),
            ],

            // Individual amounts mode
            if (!_sameAmountForAll) ...[
              Text(
                'Saisissez le montant pour chaque bénéficiaire',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 16),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.controller.selectedContacts.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final contact = widget.controller.selectedContacts[index];
                  return _buildContactAmountCard(contact);
                },
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildModeOption({
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.second : AppColors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.second : AppColors.transparent,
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
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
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
                color: isSelected
                    ? Colors.white.withOpacity(0.9)
                    : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactsListPreview() {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            children: [
              Icon(Icons.people, color: AppColors.second, size: 20),
              const SizedBox(width: 8),
              Text(
                'Bénéficiaires (${widget.controller.selectedContacts.length})',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          Wrap(
            spacing: 2,
            runSpacing: 2,
            children: widget.controller.selectedContacts.map((contact) {
              return Chip(
                padding: EdgeInsets.all(0),
                label: Text(
                  contact.displayName,
                  style: const TextStyle(fontSize: 12),
                ),
                deleteIcon: const Icon(Icons.close, size: 14),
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
    );
  }

  Widget _buildContactAmountCard(Contact contact) {
    // Get or create controller for this contact
    if (!_contactControllers.containsKey(contact.phoneNumber)) {
      final existingAmount = widget.controller.getContactAmount(
        contact.phoneNumber,
      );
      _contactControllers[contact.phoneNumber] = TextEditingController(
        text: existingAmount != null ? (existingAmount / 100).toString() : '',
      );
    }
    final controller = _contactControllers[contact.phoneNumber]!;

    return Card(
      elevation: 1,
      color: AppColors.white,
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
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  color: Colors.red,
                  iconSize: 20,
                  tooltip: 'Retirer ce contact',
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
            TextFormField(
              controller: controller,
              decoration: inputUnderlineDecoration(
                label: 'Montant',
                maxLength: 10,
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
}
