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

    if (selected != null && selected.isNotEmpty) {
      setState(() {
        _selectedContacts.clear();
        _selectedContacts.addAll(selected);

        // Store contacts in controller
        widget.controller.setSelectedContacts(selected.toList());

        // If single contact, set it in the text field
        if (selected.length == 1) {
          final contact = selected.first;
          _textController.text = contact.phoneNumber;
          widget.controller.setPhoneNumber(contact.phoneNumber);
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
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Manual phone input
        TextFormField(
          controller: _textController,
          decoration: inputUnderlineDecoration(
            label: widget.label,
            maxLength: 14,
          ),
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

        const SizedBox(height: 16),

        // Contact selector button
        OutlinedButton.icon(
          onPressed: _openContactSelector,
          icon: const Icon(Icons.contacts),
          label: const Text('Sélectionner des contacts'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.second,
            side: const BorderSide(color: AppColors.second),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            minimumSize: const Size(double.infinity, 48),
          ),
        ),

        // Display selected contacts count (chips will be shown in amount step)
        if (_selectedContacts.isNotEmpty && _selectedContacts.length > 1) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.second.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.people, color: AppColors.second, size: 20),
                const SizedBox(width: 8),
                Text(
                  '${_selectedContacts.length} destinataires sélectionnés',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.second,
                  ),
                ),
                const Spacer(),
                Text(
                  'Montants à l\'étape suivante',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
