import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/features/contacts/presentation/cubit/contacts_cubit.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/features/contacts/presentation/screens/contact_selection_bottomsheet.dart';
import 'package:welloo_sdk/src/shared/di/dependencies.dart';

/// Widget button to open contact selection bottom sheet
/// Usage example for integrating contact selection in a form
class ContactSelectorButton extends StatefulWidget {
  final ValueChanged<Set<Contact>>? onContactsSelected;
  final String buttonText;

  const ContactSelectorButton({
    super.key,
    this.onContactsSelected,
    this.buttonText = 'Sélectionner des contacts',
  });

  @override
  State<ContactSelectorButton> createState() => _ContactSelectorButtonState();
}

class _ContactSelectorButtonState extends State<ContactSelectorButton> {
  Set<Contact> _selectedContacts = {};
  late final ContactsCubit _contactsCubit;

  @override
  void initState() {
    super.initState();
    _contactsCubit = sl<ContactsCubit>();
  }

  @override
  void dispose() {
    _contactsCubit.close();
    super.dispose();
  }

  Future<void> _openContactSelector() async {
    final selected = await ContactSelectionBottomSheet.show(
      context: context,
      cubit: _contactsCubit,
      initialSelection: _selectedContacts,
    );

    if (selected != null) {
      setState(() {
        _selectedContacts = selected;
      });
      widget.onContactsSelected?.call(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutlinedButton.icon(
          onPressed: _openContactSelector,
          icon: const Icon(Icons.contacts),
          label: Text(widget.buttonText),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.second,
            side: const BorderSide(color: AppColors.second),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
        if (_selectedContacts.isNotEmpty) ...[
          const SizedBox(height: 12),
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
          label: Text(
            contact.displayName,
            style: const TextStyle(fontSize: 12),
          ),
          deleteIcon: const Icon(Icons.close, size: 16),
          onDeleted: () {
            setState(() {
              _selectedContacts.remove(contact);
            });
            widget.onContactsSelected?.call(_selectedContacts);
          },
          backgroundColor: AppColors.lightBlue,
        );
      }).toList(),
    );
  }
}
