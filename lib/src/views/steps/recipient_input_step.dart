import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:welloo_sdk/src/controllers/contact_controller.dart';
import 'package:welloo_sdk/src/controllers/transaction_controller.dart';
import 'package:welloo_sdk/src/services/contact_service_factory.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/shared/entities/contact.dart';
import 'package:welloo_sdk/src/views/screens/contact_selection_bottomsheet.dart';
import 'package:welloo_sdk/src/views/transaction_flow.dart';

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
  final Set<Contact> _selectedContacts = {};

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.controller.phoneNumber,
    );
    _contactController = ContactServiceFactory.getController();

    // Synchronize local state with controller's selected contacts
    if (widget.controller.selectedContacts.isNotEmpty) {
      _selectedContacts.addAll(widget.controller.selectedContacts);
    }

    // Listen to changes in TransactionController
    widget.controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    // Synchronize _selectedContacts with controller's contacts
    setState(() {
      _selectedContacts.clear();
      _selectedContacts.addAll(widget.controller.selectedContacts);
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _textController.dispose();
    super.dispose();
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
          // User deselected all contacts - clear everything
          _textController.clear();
          widget.controller.setSelectedContacts([]);
          widget.controller.setPhoneNumber('');
          widget.controller.setAdditionalData('');
        } else {
          // User selected one or more contacts
          _selectedContacts.addAll(selected);

          // Store contacts in controller
          widget.controller.setSelectedContacts(selected.toList());

          // If single contact, set it in the text field
          if (selected.length == 1) {
            final contact = selected.first;
            _textController.text = contact.phoneNumber;
            widget.controller.setPhoneNumber(contact.phoneNumber);
            widget.controller.setAdditionalData('');
          } else {
            // Multiple contacts: clear text field
            _textController.clear();
            // Store first contact as main phone number
            final firstContact = selected.first;
            widget.controller.setPhoneNumber(firstContact.phoneNumber);

            // Store all contacts as additional data (JSON)
            final phoneNumbers = selected.map((c) => c.phoneNumber).toList();
            widget.controller.setAdditionalData(phoneNumbers.join(','));
          }
        }
      });
    }

    // If selected == null, user cancelled - do nothing (keep existing selections)
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Manual phone input
          TextFormField(
            autofocus: true,
            controller: _textController,
            decoration: inputOutlineDecoration(
              label: widget.label,
              maxLength: 14,
            ).copyWith(focusColor: AppColors.white),
            // decoration: InputDecoration(
            //   labelText: widget.label,
            //   hintText: widget.hint,
            //   prefixIcon: const Icon(Icons.phone),
            //   border: const OutlineInputBorder(),
            // ),
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            onChanged: (value) {
              // Clear selected contacts if user types manually
              if (_selectedContacts.isNotEmpty) {
                setState(() {
                  _selectedContacts.clear();
                });
              }
              widget.controller.setPhoneNumber(value);
            },
          ),

          const SizedBox(height: 16),

          // Divider with "OU"
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'OU',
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

          // Display selected contacts count (chips will be shown in amount step)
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
                          '${_selectedContacts.length} contacts sélectionnés',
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
