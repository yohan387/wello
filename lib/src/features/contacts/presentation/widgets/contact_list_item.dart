import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/shared/extensions/formatting_extensions.dart';

/// Widget for displaying a single contact in a list
class ContactListItem extends StatelessWidget {
  final Contact contact;
  final bool isSelected;
  final VoidCallback onTap;

  const ContactListItem({
    super.key,
    required this.contact,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: _buildAvatar(),
      title: Text(
        contact.displayName.isNotEmpty
            ? contact.displayName
            : contact.phoneNumber.formatPhoneNumber(),
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
      ),
      subtitle: Row(
        children: [
          Text(
            contact.phoneNumber.formatPhoneNumber(),
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
          if (contact.isWelloUser) ...[
            const SizedBox(width: 8),
            _buildWelloBadge(),
          ],
        ],
      ),
      trailing: Checkbox(
        value: isSelected,
        onChanged: (_) => onTap(),
        activeColor: AppColors.main,
      ),
    );
  }

  /// Build avatar with initials
  Widget _buildAvatar() {
    return CircleAvatar(
      backgroundColor: AppColors.second.withOpacity(0.1),
      child: Text(
        contact.initials,
        style: const TextStyle(
          color: AppColors.second,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    );
  }

  /// Build Wello user badge
  Widget _buildWelloBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.second.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        'Wello',
        style: TextStyle(
          color: AppColors.second,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
