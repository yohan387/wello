import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:welloo_sdk/src/features/contacts/domain/repo/contact_repository.dart';
import 'package:welloo_sdk/src/features/contacts/domain/usecases/get_contacts_usecase.dart';
import 'package:welloo_sdk/src/features/contacts/domain/usecases/search_contacts_usecase.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';

/// State for contact management
sealed class ContactState {
  const ContactState();
}

class ContactInitial extends ContactState {
  const ContactInitial();
}

class ContactLoading extends ContactState {
  const ContactLoading();
}

class ContactPermissionDenied extends ContactState {
  const ContactPermissionDenied();
}

class ContactLoaded extends ContactState {
  final List<Contact> contacts;
  final List<Contact> filteredContacts;

  const ContactLoaded({required this.contacts, required this.filteredContacts});
}

class ContactError extends ContactState {
  final String message;

  const ContactError(this.message);
}

/// Controller for contact management
class ContactController extends ChangeNotifier {
  final ContactRepository _repository;
  late final GetContactsUseCase _getContactsUseCase;
  late final SearchContactsUseCase _searchContactsUseCase;

  // Current state
  ContactState _state = const ContactInitial();
  ContactState get state => _state;

  // Selected contacts for multi-selection
  final Set<Contact> _selectedContacts = {};
  Set<Contact> get selectedContacts => Set.unmodifiable(_selectedContacts);

  // All contacts
  List<Contact> _allContacts = [];

  // Search query
  String _searchQuery = '';

  ContactController({
    required ContactRepository repository,
    required SearchContactsUseCase searchContactsUseCase,
  }) : _repository = repository,
       _searchContactsUseCase = searchContactsUseCase {
    _getContactsUseCase = GetContactsUseCase(_repository);
  }

  /// Check if permission is granted and load contacts
  Future<void> initialize() async {
    _setState(const ContactLoading());

    final permissionResult = await _repository.hasPermission();

    permissionResult.fold(
      (failure) {
        log('ContactController: Error checking permission: $failure');
        _setState(ContactError('Failed to check permission: ${failure.userMessage}'));
      },
      (hasPermission) async {
        if (!hasPermission) {
          _setState(const ContactPermissionDenied());
          return;
        }

        await loadContacts();
      },
    );
  }

  /// Request permission to access contacts
  Future<void> requestPermission() async {
    _setState(const ContactLoading());

    final requestResult = await _repository.requestPermission();

    requestResult.fold(
      (failure) {
        log('ContactController: Error requesting permission: $failure');
        _setState(ContactError('Failed to request permission: ${failure.userMessage}'));
      },
      (granted) async {
        if (granted) {
          await loadContacts();
        } else {
          _setState(const ContactPermissionDenied());
        }
      },
    );
  }

  /// Load contacts from cache or device
  Future<void> loadContacts({bool forceRefresh = false}) async {
    _setState(const ContactLoading());

    final contactsResult = await _getContactsUseCase.execute(
      forceRefresh: forceRefresh,
    );

    contactsResult.fold(
      (failure) {
        log('ContactController: Error loading contacts: $failure');
        _setState(ContactError('Failed to load contacts: ${failure.userMessage}'));
      },
      (contacts) {
        _allContacts = contacts;

        // Sort contacts alphabetically by display name
        _allContacts.sort(
          (a, b) =>
              a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()),
        );

        _applySearch();

        log('ContactController: Loaded ${_allContacts.length} contacts');
      },
    );
  }

  /// Search contacts by query
  void search(String query) {
    _searchQuery = query;
    _applySearch();
  }

  /// Apply search filter
  void _applySearch() {
    final filtered = _searchContactsUseCase.execute(
      query: _searchQuery,
      allContacts: _allContacts,
    );

    _setState(
      ContactLoaded(contacts: _allContacts, filteredContacts: filtered),
    );
  }

  /// Toggle contact selection
  void toggleSelection(Contact contact) {
    if (_selectedContacts.contains(contact)) {
      _selectedContacts.remove(contact);
    } else {
      _selectedContacts.add(contact);
    }

    log('ContactController: ${_selectedContacts.length} contacts selected');
    notifyListeners();
  }

  /// Check if contact is selected
  bool isSelected(Contact contact) {
    return _selectedContacts.contains(contact);
  }

  /// Get selected contacts count
  int get selectedCount => _selectedContacts.length;

  /// Clear selected contacts
  void clearSelection() {
    _selectedContacts.clear();
    notifyListeners();
  }

  /// Reset controller
  void reset() {
    _allContacts = [];
    _selectedContacts.clear();
    _searchQuery = '';
    _setState(const ContactInitial());
    log('ContactController: Reset');
  }

  void _setState(ContactState newState) {
    _state = newState;
    notifyListeners();
  }

  @override
  void dispose() {
    log('ContactController: Disposed');
    super.dispose();
  }
}
