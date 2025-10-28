import 'package:flutter/material.dart';
import 'package:welloo_sdk/src/controllers/contact_controller.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/shared/entities/contact.dart';
import 'package:welloo_sdk/src/views/widgets/contact_list_item.dart';
import 'package:welloo_sdk/src/views/widgets/contact_search_bar.dart';

/// Bottom sheet for selecting contacts
class ContactSelectionBottomSheet extends StatefulWidget {
  final ContactController controller;

  const ContactSelectionBottomSheet({
    super.key,
    required this.controller,
  });

  /// Show the contact selection bottom sheet
  static Future<Set<Contact>?> show({
    required BuildContext context,
    required ContactController controller,
  }) async {
    return showModalBottomSheet<Set<Contact>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ContactSelectionBottomSheet(
        controller: controller,
      ),
    );
  }

  @override
  State<ContactSelectionBottomSheet> createState() =>
      _ContactSelectionBottomSheetState();
}

class _ContactSelectionBottomSheetState
    extends State<ContactSelectionBottomSheet> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize controller when bottom sheet opens
    widget.controller.initialize();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadius.xl),
          topRight: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          _buildSearchBar(),
          Expanded(child: _buildBody()),
          _buildFooter(context),
        ],
      ),
    );
  }

  /// Build header with title and close button
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppPadding.xl),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.grey[200]!,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          const Text(
            'Sélectionner des contacts',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.main,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  /// Build search bar
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(AppPadding.xl),
      child: ContactSearchBar(
        controller: _searchController,
        onChanged: (query) {
          widget.controller.search(query);
        },
        onClear: () {
          widget.controller.search('');
        },
      ),
    );
  }

  /// Build body based on state
  Widget _buildBody() {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final state = widget.controller.state;

        if (state is ContactLoading) {
          return _buildLoadingState();
        } else if (state is ContactPermissionDenied) {
          return _buildPermissionDeniedState();
        } else if (state is ContactLoaded) {
          return _buildLoadedState(state);
        } else if (state is ContactError) {
          return _buildErrorState(state);
        }

        return const SizedBox.shrink();
      },
    );
  }

  /// Build loading state
  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: AppColors.second,
          ),
          SizedBox(height: 16),
          Text(
            'Chargement des contacts...',
            style: TextStyle(
              color: AppColors.grey,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  /// Build permission denied state
  Widget _buildPermissionDeniedState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppPadding.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.contact_phone_outlined,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 24),
            const Text(
              'Permission requise',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.main,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Pour sélectionner des contacts, vous devez autoriser l\'accès à vos contacts.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => widget.controller.requestPermission(),
              icon: const Icon(Icons.check),
              label: const Text('Autoriser l\'accès'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.second,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Annuler',
                style: TextStyle(color: AppColors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build loaded state with contact list
  Widget _buildLoadedState(ContactLoaded state) {
    if (state.filteredContacts.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () => widget.controller.loadContacts(forceRefresh: true),
      color: AppColors.second,
      child: ListView.separated(
        itemCount: state.filteredContacts.length,
        separatorBuilder: (context, index) => Divider(
          height: 1,
          color: Colors.grey[200],
        ),
        itemBuilder: (context, index) {
          final contact = state.filteredContacts[index];
          final isSelected = widget.controller.isSelected(contact);

          return ContactListItem(
            contact: contact,
            isSelected: isSelected,
            onTap: () => widget.controller.toggleSelection(contact),
          );
        },
      ),
    );
  }

  /// Build empty state
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun contact trouvé',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  /// Build error state
  Widget _buildErrorState(ContactError state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppPadding.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              'Erreur',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              state.message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => widget.controller.loadContacts(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.second,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  /// Build footer with validation button
  Widget _buildFooter(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final selectedCount = widget.controller.selectedCount;

        return Container(
          padding: const EdgeInsets.all(AppPadding.xl),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border(
              top: BorderSide(
                color: Colors.grey[200]!,
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: ElevatedButton(
              onPressed: () {
                // Always allow validation, even with 0 contacts
                // This allows users to clear their selection
                Navigator.pop(
                  context,
                  widget.controller.selectedContacts,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.second,
                foregroundColor: AppColors.white,
                disabledBackgroundColor: Colors.grey[300],
                padding: const EdgeInsets.symmetric(vertical: 16),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.normal),
                ),
              ),
              child: Text(
                selectedCount > 0
                    ? 'Valider ($selectedCount contact${selectedCount > 1 ? 's' : ''})'
                    : 'Valider (aucun contact)',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
