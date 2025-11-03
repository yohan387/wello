import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/contacts/presentation/cubit/contacts_cubit.dart';
import 'package:welloo_sdk/src/features/transactions/presentation/cubit/transaction_flow/transaction_flow_cubit.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/features/contacts/presentation/screens/contact_selection_bottomsheet.dart';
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
    _textController = TextEditingController(text: widget.cubit.phoneNumber);
    _contactsCubit = sl<ContactsCubit>();

    _syncWithCubit();
  }

  @override
  void didUpdateWidget(RecipientInputStep oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Synchroniser avec le cubit si les contacts ont changé
    if (oldWidget.cubit.selectedContacts != widget.cubit.selectedContacts) {
      _syncWithCubit();
    }
  }

  /// Synchronise l'état local avec le cubit parent
  void _syncWithCubit() {
    print('🔄 DEBUG RecipientInputStep - Synchronisation avec cubit: ${widget.cubit.selectedContacts.length} contacts');
    setState(() {
      _selectedContacts.clear();
      if (widget.cubit.selectedContacts.isNotEmpty) {
        _selectedContacts.addAll(widget.cubit.selectedContacts);
      }
      print('🔄 DEBUG RecipientInputStep - Après sync: ${_selectedContacts.length} contacts locaux');
    });
  }

  /// Vérifie si les contacts locaux sont désynchronisés avec le cubit
  bool _isOutOfSync() {
    if (_selectedContacts.length != widget.cubit.selectedContacts.length) {
      return true;
    }

    // Vérifier si les mêmes contacts sont présents
    for (final contact in widget.cubit.selectedContacts) {
      if (!_selectedContacts.contains(contact)) {
        return true;
      }
    }

    return false;
  }

  @override
  void dispose() {
    _textController.dispose();
    _contactsCubit.close();
    super.dispose();
  }

  bool _isPhoneNumberValid(String phone) {
    final cleanPhone = phone.replaceAll(' ', '');

    if (cleanPhone.length != 10 || !RegExp(r'^\d{10}$').hasMatch(cleanPhone)) {
      return false;
    }

    if (widget.cubit.selectedProvider != null &&
        widget.cubit.selectedProvider!.phoneNumberPrefixes.isNotEmpty) {
      return widget.cubit.selectedProvider!.isValidPhoneNumber(cleanPhone);
    }

    return true;
  }

  String? _getPhoneValidationMessage(String phone) {
    final cleanPhone = phone.replaceAll(' ', '');

    if (cleanPhone.isEmpty || cleanPhone.length < 10) {
      return null;
    }

    if (cleanPhone.length != 10 || !RegExp(r'^\d{10}$').hasMatch(cleanPhone)) {
      return 'Le numéro doit contenir exactement 10 chiffres';
    }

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
    final allPhoneNumbers = [
      ..._manualPhoneNumbers,
      ..._selectedContacts.map((c) => c.phoneNumber),
    ];

    if (allPhoneNumbers.isEmpty) {
      widget.cubit.setSelectedContacts([]);
      widget.cubit.setPhoneNumber('');
      widget.cubit.setAdditionalData('');
    } else if (allPhoneNumbers.length == 1) {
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
    final selected = await ContactSelectionBottomSheet.show(
      context: context,
      cubit: _contactsCubit,
      initialSelection: _selectedContacts,
    );

    if (selected != null) {
      print('🔍 DEBUG RecipientInputStep - Contacts sélectionnés: ${selected.length}');
      print('🔍 DEBUG RecipientInputStep - Avant clear: ${_selectedContacts.length}');

      setState(() {
        _selectedContacts
          ..clear()
          ..addAll(selected);
        print('🔍 DEBUG RecipientInputStep - Après addAll: ${_selectedContacts.length}');
        _updateControllerWithAllRecipients();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Synchroniser avec le cubit si désynchronisé (ex: suppression dans l'étape suivante)
    if (_isOutOfSync()) {
      // Utiliser WidgetsBinding pour éviter d'appeler setState pendant le build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _syncWithCubit();
        }
      });
    }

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
