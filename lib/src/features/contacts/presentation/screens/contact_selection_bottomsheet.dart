import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:welloo_sdk/src/features/contacts/presentation/cubit/contacts_cubit.dart';
import 'package:welloo_sdk/src/shared/constants/constants.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/features/contacts/presentation/widgets/contact_list_item.dart';
import 'package:welloo_sdk/src/features/contacts/presentation/widgets/contact_search_bar.dart';

/// Bottom sheet for selecting contacts
class ContactSelectionBottomSheet extends StatefulWidget {
  final ContactsCubit cubit;
  final Set<Contact>? initialSelection;

  const ContactSelectionBottomSheet({
    super.key,
    required this.cubit,
    this.initialSelection,
  });

  /// Show the contact selection bottom sheet
  static Future<Set<Contact>?> show({
    required BuildContext context,
    required ContactsCubit cubit,
    Set<Contact>? initialSelection,
  }) async {
    return showModalBottomSheet<Set<Contact>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BlocProvider.value(
        value: cubit,
        child: ContactSelectionBottomSheet(
          cubit: cubit,
          initialSelection: initialSelection,
        ),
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
    widget.cubit.initialize(initialSelection: widget.initialSelection);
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
      padding: const EdgeInsets.only(
        left: AppPadding.xl,
        right: AppPadding.xl,
        top: AppPadding.xl,
        bottom: AppPadding.large,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[200]!, width: 1)),
      ),
      child: Row(
        children: [
          const Text(
            'Sélectionnez des contacts',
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
          widget.cubit.search(query);
        },
        onClear: () {
          widget.cubit.search('');
        },
      ),
    );
  }

  /// Build body based on state
  Widget _buildBody() {
    return BlocBuilder<ContactsCubit, ContactsState>(
      builder: (context, state) {
        if (state is ContactsLoading) {
          return _buildLoadingState();
        } else if (state is ContactsPermissionDenied) {
          return _buildPermissionDeniedState();
        } else if (state is ContactsLoaded) {
          return _buildLoadedState(state);
        } else if (state is ContactsError) {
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
          CircularProgressIndicator(color: AppColors.second),
          SizedBox(height: 16),
          Text(
            'Chargement des contacts...',
            style: TextStyle(color: AppColors.grey, fontSize: 14),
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
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => widget.cubit.requestPermission(),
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
  Widget _buildLoadedState(ContactsLoaded state) {
    if (state.filteredContacts.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: () => widget.cubit.loadContacts(forceRefresh: true),
      color: AppColors.second,
      child: ListView.separated(
        itemCount: state.filteredContacts.length,
        separatorBuilder: (context, index) =>
            Divider(height: 1, color: Colors.grey[200]),
        itemBuilder: (context, index) {
          final contact = state.filteredContacts[index];
          final isSelected = widget.cubit.isSelected(contact);

          return ContactListItem(
            contact: contact,
            isSelected: isSelected,
            onTap: () => widget.cubit.toggleSelection(contact),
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
          Icon(Icons.search_off, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Aucun contact trouvé',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  /// Build error state
  Widget _buildErrorState(ContactsError state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppPadding.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 80, color: Colors.grey[300]),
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
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => widget.cubit.loadContacts(),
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
    return BlocBuilder<ContactsCubit, ContactsState>(
      builder: (context, state) {
        final selectedCount = widget.cubit.selectedCount;

        return Container(
          padding: const EdgeInsets.all(AppPadding.xl),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border(top: BorderSide(color: Colors.grey[200]!, width: 1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context, widget.cubit.selectedContacts);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.main,
                foregroundColor: AppColors.white,
                disabledBackgroundColor: Colors.grey[300],
                padding: const EdgeInsets.symmetric(vertical: 16),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.large),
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
