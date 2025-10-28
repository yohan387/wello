import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:welloo_sdk/src/services/contact_repository.dart';
import 'package:welloo_sdk/src/services/usecases/get_contacts_usecase.dart';
import 'package:welloo_sdk/src/services/usecases/request_permission_usecase.dart';
import 'package:welloo_sdk/src/shared/entities/contact.dart';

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

  const ContactLoaded({
    required this.contacts,
    required this.filteredContacts,
  });
}

class ContactError extends ContactState {
  final String message;

  const ContactError(this.message);
}

/// Controller for contact management
class ContactController extends ChangeNotifier {
  final ContactRepository _repository;
  late final GetContactsUseCase _getContactsUseCase;
  late final RequestPermissionUseCase _requestPermissionUseCase;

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

  ContactController({required ContactRepository repository})
      : _repository = repository {
    _getContactsUseCase = GetContactsUseCase(_repository);
    _requestPermissionUseCase = RequestPermissionUseCase(_repository);
  }

  /// Check if permission is granted and load contacts
  Future<void> initialize() async {
    _setState(const ContactLoading());

    try {
      final hasPermission = await _repository.hasPermission();

      if (!hasPermission) {
        _setState(const ContactPermissionDenied());
        return;
      }

      await loadContacts();
    } catch (e) {
      log('ContactController: Error initializing: $e');
      _setState(ContactError('Failed to initialize: ${e.toString()}'));
    }
  }

  /// Request permission to access contacts
  Future<void> requestPermission() async {
    _setState(const ContactLoading());

    try {
      final granted = await _requestPermissionUseCase.execute();

      if (granted) {
        await loadContacts();
      } else {
        _setState(const ContactPermissionDenied());
      }
    } catch (e) {
      log('ContactController: Error requesting permission: $e');
      _setState(ContactError('Failed to request permission: ${e.toString()}'));
    }
  }

  /// Load contacts from cache or device
  Future<void> loadContacts({bool forceRefresh = false}) async {
    _setState(const ContactLoading());

    try {
      final contacts = await _getContactsUseCase.execute(
        forceRefresh: forceRefresh,
      );

      _allContacts = contacts;

      // Sort contacts alphabetically by display name
      _allContacts.sort(
        (a, b) => a.displayName.toLowerCase().compareTo(
              b.displayName.toLowerCase(),
            ),
      );

      _applySearch();

      log('ContactController: Loaded ${_allContacts.length} contacts');
    } catch (e) {
      log('ContactController: Error loading contacts: $e');
      _setState(ContactError('Failed to load contacts: ${e.toString()}'));
    }
  }

  /// Search contacts by query
  void search(String query) {
    _searchQuery = query;
    _applySearch();
  }

  /// Apply search filter
  void _applySearch() {
    final filtered = _searchQuery.isEmpty
        ? _allContacts
        : _allContacts.where((contact) {
            final displayName = contact.displayName.toLowerCase();
            final phoneNumber = contact.phoneNumber.toLowerCase();
            final query = _searchQuery.toLowerCase();

            return displayName.contains(query) || phoneNumber.contains(query);
          }).toList();

    _setState(ContactLoaded(
      contacts: _allContacts,
      filteredContacts: filtered,
    ));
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

  /// Select all visible contacts
  void selectAll() {
    if (_state is ContactLoaded) {
      final loaded = _state as ContactLoaded;
      _selectedContacts.addAll(loaded.filteredContacts);
      log('ContactController: Selected all ${_selectedContacts.length} contacts');
      notifyListeners();
    }
  }

  /// Deselect all contacts
  void deselectAll() {
    _selectedContacts.clear();
    log('ContactController: Deselected all contacts');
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
