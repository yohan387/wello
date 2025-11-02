import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/contacts/presentation/cubit/contacts_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_flow/transaction_flow_cubit.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/features/contacts/views/screens/contact_selection_bottomsheet.dart';
import 'package:welloo_sdk/src/shared/di/dependencies.dart';
import 'package:welloo_sdk/src/shared/extensions/formatting_extensions.dart';
import 'package:welloo_sdk/src/shared/widgets/phone_input.dart';

/// Step for selecting recipient(s) for transfer
/// Supports both manual phone input and contact selection
class RecipientInputStep extends StatefulWidget {
  final TransactionFlowCubit cubit;
  final String label;
  final String hint;

  const RecipientInputStep({
    super.key,
    required this.cubit,
    this.label = 'Destinataire(s)',
    this.hint = 'Entrez le numéro ou sélectionnez des contacts',
  });

  @override
  State<RecipientInputStep> createState() => _RecipientInputStepState();
}

class _RecipientInputStepState extends State<RecipientInputStep> {
  late TextEditingController _textController;
  late ContactsCubit _contactsCubit;
  final Set<Contact> _selectedContacts = {}; // Real contacts from selector only
  final List<String> _manualPhoneNumbers =
      []; // List of manually added phone numbers

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.cubit.phoneNumber,
    );
    _contactsCubit = sl<ContactsCubit>();

    // Synchronize local state with controller's selected contacts
    if (widget.cubit.selectedContacts.isNotEmpty) {
      _selectedContacts.addAll(widget.cubit.selectedContacts);
    }

    // No need to listen to cubit changes - we use local state
  }

  @override
  void dispose() {
    _textController.dispose();
    _contactsCubit.close();
    super.dispose();
  }

  bool _isPhoneNumberValid(String phone) {
    // Remove spaces before validation (PhoneInput adds spaces for formatting)
    final cleanPhone = phone.replaceAll(' ', '');

    // Check basic length and format
    if (cleanPhone.length != 10 || !RegExp(r'^\d{10}$').hasMatch(cleanPhone)) {
      return false;
    }

    // Check provider-specific prefix validation if provider is selected
    if (widget.cubit.selectedProvider != null &&
        widget.cubit.selectedProvider!.phoneNumberPrefixes.isNotEmpty) {
      return widget.cubit.selectedProvider!.isValidPhoneNumber(cleanPhone);
    }

    return true;
  }

  String? _getPhoneValidationMessage(String phone) {
    // Remove spaces before validation
    final cleanPhone = phone.replaceAll(' ', '');

    // Empty or too short - no message yet
    if (cleanPhone.isEmpty || cleanPhone.length < 10) {
      return null;
    }

    // Check basic length and format
    if (cleanPhone.length != 10 || !RegExp(r'^\d{10}$').hasMatch(cleanPhone)) {
      return 'Le numéro doit contenir exactement 10 chiffres';
    }

    // Check provider-specific prefix validation
    if (widget.cubit.selectedProvider != null &&
        widget.cubit.selectedProvider!.phoneNumberPrefixes.isNotEmpty) {
      if (!widget.cubit.selectedProvider!.isValidPhoneNumber(cleanPhone)) {
        final prefixes = widget.cubit.selectedProvider!.phoneNumberPrefixes
            .join(', ');
        return '${widget.cubit.selectedProvider!.displayName} accepte uniquement les numéros commençant par: $prefixes';
      }
    }

    return null;
  }

  void _addManualPhoneNumber() {
    // Remove spaces from formatted phone (PhoneInput adds spaces)
    final phone = _textController.text.trim().replaceAll(' ', '');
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
      widget.cubit.setSelectedContacts([]);
      widget.cubit.setPhoneNumber('');
      widget.cubit.setAdditionalData('');
    } else if (allPhoneNumbers.length == 1) {
      // Single recipient
      final phone = allPhoneNumbers.first;
      final contact = _selectedContacts.firstWhere(
        (c) => c.phoneNumber == phone,
        orElse: () =>
            Contact(phoneNumber: phone, firstName: phone, lastName: ''),
      );
      widget.cubit.setSelectedContacts([contact]);
      widget.cubit.setPhoneNumber(phone);
      widget.cubit.setAdditionalData('');
    } else {
      // Multiple recipients
      final contacts = allPhoneNumbers.map((phone) {
        return _selectedContacts.firstWhere(
          (c) => c.phoneNumber == phone,
          orElse: () =>
              Contact(phoneNumber: phone, firstName: phone, lastName: ''),
        );
      }).toList();

      widget.cubit.setSelectedContacts(contacts);
      widget.cubit.setPhoneNumber(contacts.first.phoneNumber);
      widget.cubit.setAdditionalData(allPhoneNumbers.join(','));
    }
  }

  Future<void> _openContactSelector() async {
    // Synchronize ContactController with local selected contacts state
    // (which is already synced with TransactionController via _onControllerChanged)
    _contactsCubit.clearSelection();
    for (final contact in _selectedContacts) {
      _contactsCubit.toggleSelection(contact);
    }

    final selected = await ContactSelectionBottomSheet.show(
      context: context,
      cubit: _contactsCubit,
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
    final validationMessage = _getPhoneValidationMessage(currentPhone);
    final totalRecipients =
        _manualPhoneNumbers.length + _selectedContacts.length;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8),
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
              spacing: 4,
              runSpacing: 0,
              children: _manualPhoneNumbers.map((phone) {
                return Chip(
                  backgroundColor: AppColors.second.withValues(alpha: 0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  side: BorderSide(
                    color: AppColors.second.withValues(alpha: 0.3),
                  ),
                  label: Text(
                    phone.formatPhoneNumber(),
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
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 8),
          // Manual phone input with add button
          Row(
            children: [
              Expanded(
                child: PhoneInput(
                  controller: _textController,
                  autofocus: totalRecipients == 0,
                  label: _manualPhoneNumbers.isEmpty
                      ? widget.label
                      : 'Ajouter un autre numéro',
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

              // Add button - only show when phone is valid
              if (isCurrentPhoneValid) ...[
                const SizedBox(width: 8),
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
            ],
          ),

          // Validation error message
          if (validationMessage != null) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: Colors.orange[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      validationMessage,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.orange[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Divider with "OU" or "ET"
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _manualPhoneNumbers.isNotEmpty && _selectedContacts.isNotEmpty
                      ? 'ET'
                      : 'OU',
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
                  Expanded(
                    child: Padding(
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
