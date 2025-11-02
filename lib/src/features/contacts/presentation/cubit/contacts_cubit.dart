import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/features/contacts/domain/usecases/get_contacts_usecase.dart';
import 'package:welloo_sdk/src/features/contacts/domain/usecases/search_contacts_usecase.dart';
import 'package:welloo_sdk/src/features/contacts/domain/repo/contact_repository.dart';

part 'contacts_state.dart';

/// Cubit pour gérer l'état des contacts
///
/// Gère le chargement, la recherche et la sélection de contacts
class ContactsCubit extends Cubit<ContactsState> {
  final ContactRepository _repository;
  final GetContactsUseCase _getContacts;
  final SearchContactsUseCase _searchContacts;

  String _searchQuery = '';
  List<Contact> _allContacts = [];

  ContactsCubit({
    required ContactRepository repository,
    required GetContactsUseCase getContacts,
    required SearchContactsUseCase searchContacts,
  })  : _repository = repository,
        _getContacts = getContacts,
        _searchContacts = searchContacts,
        super(ContactsInitial());

  /// Vérifie les permissions et charge les contacts
  Future<void> initialize() async {
    emit(ContactsLoading());

    final permissionResult = await _repository.hasPermission();

    permissionResult.fold(
      (failure) {
        log('ContactsCubit: Error checking permission: $failure');
        emit(ContactsError('Failed to check permission: ${failure.userMessage}'));
      },
      (hasPermission) async {
        if (!hasPermission) {
          emit(ContactsPermissionDenied());
          return;
        }

        await loadContacts();
      },
    );
  }

  /// Demande la permission d'accéder aux contacts
  Future<void> requestPermission() async {
    emit(ContactsLoading());

    final requestResult = await _repository.requestPermission();

    requestResult.fold(
      (failure) {
        log('ContactsCubit: Error requesting permission: $failure');
        emit(ContactsError('Failed to request permission: ${failure.userMessage}'));
      },
      (granted) async {
        if (granted) {
          await loadContacts();
        } else {
          emit(ContactsPermissionDenied());
        }
      },
    );
  }

  /// Charge les contacts depuis le cache ou l'appareil
  Future<void> loadContacts({bool forceRefresh = false}) async {
    emit(ContactsLoading());

    final contactsResult = await _getContacts.execute(
      forceRefresh: forceRefresh,
    );

    contactsResult.fold(
      (failure) {
        log('ContactsCubit: Error loading contacts: $failure');
        emit(ContactsError('Failed to load contacts: ${failure.userMessage}'));
      },
      (contacts) {
        _allContacts = contacts;

        // Trier les contacts alphabétiquement par nom
        _allContacts.sort(
          (a, b) =>
              a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()),
        );

        _applySearch();

        log('ContactsCubit: Loaded ${_allContacts.length} contacts');
      },
    );
  }

  /// Recherche des contacts par requête
  void search(String query) {
    _searchQuery = query;
    _applySearch();
  }

  /// Applique le filtre de recherche
  void _applySearch() {
    final filtered = _searchContacts.execute(
      query: _searchQuery,
      allContacts: _allContacts,
    );

    // Préserver la sélection si on est déjà en état ContactsLoaded
    final currentSelection = state is ContactsLoaded
        ? (state as ContactsLoaded).selectedContacts
        : <Contact>{};

    emit(
      ContactsLoaded(
        contacts: _allContacts,
        filteredContacts: filtered,
        selectedContacts: currentSelection,
      ),
    );
  }

  /// Active/Désactive la sélection d'un contact
  void toggleSelection(Contact contact) {
    if (state is ContactsLoaded) {
      final currentState = state as ContactsLoaded;
      final newSelection = Set<Contact>.from(currentState.selectedContacts);

      if (newSelection.contains(contact)) {
        newSelection.remove(contact);
      } else {
        newSelection.add(contact);
      }

      log('ContactsCubit: ${newSelection.length} contacts selected');

      emit(currentState.copyWith(selectedContacts: newSelection));
    }
  }

  /// Vérifie si un contact est sélectionné
  bool isSelected(Contact contact) {
    if (state is ContactsLoaded) {
      return (state as ContactsLoaded).selectedContacts.contains(contact);
    }
    return false;
  }

  /// Obtient le nombre de contacts sélectionnés
  int get selectedCount {
    if (state is ContactsLoaded) {
      return (state as ContactsLoaded).selectedContacts.length;
    }
    return 0;
  }

  /// Obtient les contacts sélectionnés
  Set<Contact> get selectedContacts {
    if (state is ContactsLoaded) {
      return (state as ContactsLoaded).selectedContacts;
    }
    return {};
  }

  /// Efface la sélection de contacts
  void clearSelection() {
    if (state is ContactsLoaded) {
      final currentState = state as ContactsLoaded;
      emit(currentState.copyWith(selectedContacts: {}));
      log('ContactsCubit: Selection cleared');
    }
  }

  /// Réinitialise le cubit
  void reset() {
    _allContacts = [];
    _searchQuery = '';
    emit(ContactsInitial());
    log('ContactsCubit: Reset');
  }
}
