import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:welloo_sdk/src/features/contacts/views/contact_controller.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_controller.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/features/contacts/views/screens/contact_selection_bottomsheet.dart';
import 'package:welloo_sdk/src/features/transactions/views/transaction_flow.dart';
import 'package:welloo_sdk/src/shared/di/dependencies.dart';

/// Step for selecting recipient(s) for transfer
/// Supports both manual phone input and contact selection
class RecipientInputStep extends StatefulWidget {
  final TransactionController controller;
  final String label;
  final String hint;

  const RecipientInputStep({
    super.key,
    required this.controller,
    this.label = 'Destinataire(s)',
    this.hint = 'Entrez le numéro ou sélectionnez des contacts',
  });

  @override
  State<RecipientInputStep> createState() => _RecipientInputStepState();
}

class _RecipientInputStepState extends State<RecipientInputStep> {
  late TextEditingController _textController;
  late ContactController _contactController;
  final Set<Contact> _selectedContacts = {}; // Real contacts from selector only
  final List<String> _manualPhoneNumbers =
      []; // List of manually added phone numbers

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.controller.phoneNumber,
    );
    _contactController = sl<ContactController>();

    // Synchronize local state with controller's selected contacts
    if (widget.controller.selectedContacts.isNotEmpty) {
      _selectedContacts.addAll(widget.controller.selectedContacts);
    }

    // Listen to changes in TransactionController
    widget.controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    // Don't sync back - we manage the state ourselves
    // This prevents double counting when we add manual numbers
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _textController.dispose();
    super.dispose();
  }

  bool _isPhoneNumberValid(String phone) {
    return phone.length == 10 && RegExp(r'^\d{10}$').hasMatch(phone);
  }

  void _addManualPhoneNumber() {
    final phone = _textController.text.trim();
    if (_isPhoneNumberValid(phone) && !_manualPhoneNumbers.contains(phone)) {
      setState(() {
        _manualPhoneNumbers.add(phone);
        _textController.clear();
        _updateControllerWithAllRecipients();
      });
    }
  }

  void _removeManualPhoneNumber(String phone) {
    setState(() {
      _manualPhoneNumbers.remove(phone);
      _updateControllerWithAllRecipients();
    });
  }

  void _updateControllerWithAllRecipients() {
    // Combine manual phone numbers and contacts
    final allPhoneNumbers = [
      ..._manualPhoneNumbers,
      ..._selectedContacts.map((c) => c.phoneNumber),
    ];

    if (allPhoneNumbers.isEmpty) {
      widget.controller.setSelectedContacts([]);
      widget.controller.setPhoneNumber('');
      widget.controller.setAdditionalData('');
    } else if (allPhoneNumbers.length == 1) {
      // Single recipient
      final phone = allPhoneNumbers.first;
      final contact = _selectedContacts.firstWhere(
        (c) => c.phoneNumber == phone,
        orElse: () =>
            Contact(phoneNumber: phone, firstName: phone, lastName: ''),
      );
      widget.controller.setSelectedContacts([contact]);
      widget.controller.setPhoneNumber(phone);
      widget.controller.setAdditionalData('');
    } else {
      // Multiple recipients
      final contacts = allPhoneNumbers.map((phone) {
        return _selectedContacts.firstWhere(
          (c) => c.phoneNumber == phone,
          orElse: () =>
              Contact(phoneNumber: phone, firstName: phone, lastName: ''),
        );
      }).toList();

      widget.controller.setSelectedContacts(contacts);
      widget.controller.setPhoneNumber(contacts.first.phoneNumber);
      widget.controller.setAdditionalData(allPhoneNumbers.join(','));
    }
  }

  Future<void> _openContactSelector() async {
    // Synchronize ContactController with TransactionController's selected contacts
    _contactController.clearSelection();
    for (final contact in widget.controller.selectedContacts) {
      _contactController.toggleSelection(contact);
    }

    final selected = await ContactSelectionBottomSheet.show(
      context: context,
      controller: _contactController,
    );

    // Handle all cases: null (cancelled), empty (all deselected), or with contacts
    if (selected != null) {
      setState(() {
        _selectedContacts.clear();

        if (selected.isEmpty) {
          // User deselected all contacts - update with manual numbers only
          _selectedContacts.clear();
          _updateControllerWithAllRecipients();
        } else {
          // User selected one or more contacts
          _selectedContacts.addAll(selected);
          _updateControllerWithAllRecipients();
        }
      });
    }

    // If selected == null, user cancelled - do nothing (keep existing selections)
  }

  @override
  Widget build(BuildContext context) {
    final currentPhone = _textController.text.trim();
    final isCurrentPhoneValid = _isPhoneNumberValid(currentPhone);
    final totalRecipients =
        _manualPhoneNumbers.length + _selectedContacts.length;

    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Display chips for manually added phone numbers
          if (_manualPhoneNumbers.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _manualPhoneNumbers.map((phone) {
                return Chip(
                  backgroundColor: AppColors.second.withValues(alpha: 0.1),
                  label: Text(
                    phone,
                    style: TextStyle(
                      color: AppColors.second,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  deleteIcon: Icon(
                    Icons.close,
                    size: 18,
                    color: AppColors.second,
                  ),
                  onDeleted: () => _removeManualPhoneNumber(phone),
                  side: BorderSide(
                    color: AppColors.second.withValues(alpha: 0.3),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
          ],

          // Manual phone input with add button
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  autofocus: totalRecipients == 0,
                  controller: _textController,
                  decoration: inputOutlineDecoration(
                    label: _manualPhoneNumbers.isEmpty
                        ? widget.label
                        : 'Ajouter un autre numéro',
                    maxLength: 14,
                  ).copyWith(focusColor: AppColors.white),
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  onChanged: (value) {
                    setState(() {}); // Refresh to update button state
                  },
                  onFieldSubmitted: (_) {
                    if (isCurrentPhoneValid) {
                      _addManualPhoneNumber();
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              // Add button - only show when phone is valid
              if (isCurrentPhoneValid)
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.second,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(Icons.add, color: Colors.white),
                    onPressed: _addManualPhoneNumber,
                    tooltip: 'Ajouter ce numéro',
                  ),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Divider with "OU" or "ET"
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _manualPhoneNumbers.isEmpty ? 'OU' : 'ET',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Expanded(child: Divider()),
            ],
          ),

          // Contact selector button
          if (_selectedContacts.isEmpty)
            TextButton(
              onPressed: _openContactSelector,
              child: Center(
                child: Text(
                  textAlign: TextAlign.center,
                  "Sélectionner parmis vos contacts",
                  style: TextStyle(color: AppColors.second),
                ),
              ),
            ),

          // Display selected contacts count (original presentation)
          if (_selectedContacts.isNotEmpty) ...[
            GestureDetector(
              onTap: _openContactSelector,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${_selectedContacts.length} contact${_selectedContacts.length > 1 ? 's' : ''} sélectionné${_selectedContacts.length > 1 ? 's' : ''}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'Montant(s) à indiquer à l\'étape suivante',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.edit, color: AppColors.second),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
