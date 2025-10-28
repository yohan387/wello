import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:welloo_sdk/src/controllers/contact_controller.dart';
import 'package:welloo_sdk/src/controllers/transaction_controller.dart';
import 'package:welloo_sdk/src/services/contact_service_factory.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/shared/entities/contact.dart';
import 'package:welloo_sdk/src/views/screens/contact_selection_bottomsheet.dart';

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
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _openContactSelector() async {
    final selected = await ContactSelectionBottomSheet.show(
      context: context,
      controller: _contactController,
    );

    if (selected != null && selected.isNotEmpty) {
      setState(() {
        _selectedContacts.clear();
        _selectedContacts.addAll(selected);

        // If single contact, set it in the text field
        if (selected.length == 1) {
          final contact = selected.first;
          _textController.text = contact.phoneNumber;
          widget.controller.setPhoneNumber(contact.phoneNumber);
        } else {
          // Multiple contacts: clear text field and store in additionalData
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

  void _removeContact(Contact contact) {
    setState(() {
      _selectedContacts.remove(contact);

      if (_selectedContacts.isEmpty) {
        _textController.clear();
        widget.controller.setPhoneNumber('');
        widget.controller.setAdditionalData('');
      } else if (_selectedContacts.length == 1) {
        final remaining = _selectedContacts.first;
        _textController.text = remaining.phoneNumber;
        widget.controller.setPhoneNumber(remaining.phoneNumber);
        widget.controller.setAdditionalData('');
      } else {
        final firstContact = _selectedContacts.first;
        widget.controller.setPhoneNumber(firstContact.phoneNumber);
        final phoneNumbers = _selectedContacts.map((c) => c.phoneNumber).toList();
        widget.controller.setAdditionalData(phoneNumbers.join(','));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Manual phone input
        TextField(
          controller: _textController,
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            prefixIcon: const Icon(Icons.phone),
            border: const OutlineInputBorder(),
          ),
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
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            minimumSize: const Size(double.infinity, 48),
          ),
        ),

        // Display selected contacts
        if (_selectedContacts.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            '${_selectedContacts.length} destinataire${_selectedContacts.length > 1 ? 's' : ''} sélectionné${_selectedContacts.length > 1 ? 's' : ''}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          _buildSelectedContactsChips(),
        ],
      ],
    );
  }

  Widget _buildSelectedContactsChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _selectedContacts.map((contact) {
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
          label: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                contact.displayName,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                contact.phoneNumber,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          deleteIcon: const Icon(Icons.close, size: 16),
          onDeleted: () => _removeContact(contact),
          backgroundColor: AppColors.lightBlue,
        );
      }).toList(),
    );
  }
}
