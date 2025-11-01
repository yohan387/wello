import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/transactions/controllers/transaction_controller.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/shared/widgets/amount_input.dart';

/// Amount input step for transfers (supports multiple recipients with individual amounts)
class TransferAmountInputStep extends StatefulWidget {
  final TransactionController controller;

  const TransferAmountInputStep({super.key, required this.controller});

  @override
  State<TransferAmountInputStep> createState() =>
      _TransferAmountInputStepState();
}

class _TransferAmountInputStepState extends State<TransferAmountInputStep> {
  // Mode selection: true = same amount for all, false = individual amounts
  bool _sameAmountForAll = true;

  // GlobalKey for AnimatedList
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();

  // FocusNodes for amount fields (for keyboard navigation)
  final List<FocusNode> _focusNodes = [];

  @override
  void initState() {
    super.initState();
    _initializeFocusNodes();
  }

  @override
  void dispose() {
    _disposeFocusNodes();
    super.dispose();
  }

  void _initializeFocusNodes() {
    _disposeFocusNodes(); // Clean up existing nodes
    _focusNodes.clear();
    for (int i = 0; i < widget.controller.selectedContacts.length; i++) {
      _focusNodes.add(FocusNode());
    }
  }

  void _disposeFocusNodes() {
    for (final node in _focusNodes) {
      node.dispose();
    }
  }

  void _ensureFocusNodesCount() {
    final contactsCount = widget.controller.selectedContacts.length;
    if (_focusNodes.length != contactsCount) {
      _initializeFocusNodes();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasMultipleContacts = widget.controller.selectedContacts.length > 1;

    // Ensure we have the right number of focus nodes
    if (!_sameAmountForAll) {
      _ensureFocusNodesCount();
    }

    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Show single amount field if single contact
          if (!hasMultipleContacts) ...[
            AmountInput(
              label: 'Montant',
              helperText: 'Saisissez le montant à envoyer en FCFA',
              initialAmount: widget.controller.amount,
              onChanged: (amountInCents) =>
                  widget.controller.setAmount(amountInCents),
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
              AmountInput(
                label: 'Montant',
                initialAmount: widget.controller.amount,
                onChanged: (amountInCents) {
                  // Set same amount for all contacts
                  for (final contact in widget.controller.selectedContacts) {
                    widget.controller.setContactAmount(
                      contact.phoneNumber,
                      amountInCents,
                    );
                  }
                  setState(() {}); // Refresh to update summary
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
              AnimatedList(
                key: _listKey,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                initialItemCount: widget.controller.selectedContacts.length,
                itemBuilder: (context, index, animation) {
                  if (index >= widget.controller.selectedContacts.length) {
                    return const SizedBox.shrink();
                  }
                  final contact = widget.controller.selectedContacts[index];
                  return _buildAnimatedContactAmountCard(
                    contact,
                    animation,
                    index,
                  );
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
            spacing: 4,
            runSpacing: 0,
            children: widget.controller.selectedContacts.map((contact) {
              return Chip(
                backgroundColor: AppColors.second.withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                side: BorderSide(
                  color: AppColors.second.withValues(alpha: 0.3),
                ),
                padding: EdgeInsets.all(0),
                label: Text(
                  contact.displayName,
                  style: const TextStyle(fontSize: 12),
                ),
                deleteIcon: const Icon(Icons.close, size: 14),
                onDeleted: () {
                  setState(() {
                    widget.controller.removeContact(contact);
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedContactAmountCard(
    Contact contact,
    Animation<double> animation,
    int index,
  ) {
    return ScaleTransition(
      scale: animation.drive(
        Tween<double>(
          begin: 0.0, // Start from zero scale
          end: 1.0, // End at normal size
        ).chain(CurveTween(curve: Curves.easeOutBack)),
      ),
      child: FadeTransition(
        opacity: animation,
        child: _buildContactAmountCard(contact, index),
      ),
    );
  }

  Widget _buildContactAmountCard(Contact contact, int index) {
    final isLastContact =
        index == widget.controller.selectedContacts.length - 1;
    final focusNode = index < _focusNodes.length ? _focusNodes[index] : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4, top: 8),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Card(
            elevation: 0.4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            color: AppColors.lightBlue,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              contact.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              contact.phoneNumber,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      Flexible(
                        child: AmountInput(
                          label: 'Montant',
                          focusNode: focusNode,
                          textInputAction: isLastContact
                              ? TextInputAction.done
                              : TextInputAction.next,
                          onFieldSubmitted: isLastContact
                              ? null
                              : () {
                                  // Move focus to next field
                                  if (index + 1 < _focusNodes.length) {
                                    _focusNodes[index + 1].requestFocus();
                                  }
                                },
                          initialAmount: widget.controller.getContactAmount(
                            contact.phoneNumber,
                          ),
                          onChanged: (amountInCents) {
                            widget.controller.setContactAmount(
                              contact.phoneNumber,
                              amountInCents,
                            );
                            setState(() {}); // Refresh to update summary
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: -8,
            right: -8,
            child: GestureDetector(
              onTap: () => _removeContactWithAnimation(contact, index),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(Icons.close, color: Colors.red, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _removeContactWithAnimation(Contact contact, int index) {
    final removedContact = contact;

    // Remove from AnimatedList with animation
    _listKey.currentState?.removeItem(
      index,
      (context, animation) => SlideTransition(
        position: animation.drive(
          Tween<Offset>(
            begin: Offset.zero,
            end: const Offset(1, 0), // Slide to right
          ).chain(CurveTween(curve: Curves.easeIn)),
        ),
        child: FadeTransition(
          opacity: animation,
          child: _buildContactAmountCard(removedContact, index),
        ),
      ),
      duration: const Duration(milliseconds: 300),
    );

    // Remove from controller
    setState(() {
      widget.controller.removeContact(contact);
    });
  }
}
