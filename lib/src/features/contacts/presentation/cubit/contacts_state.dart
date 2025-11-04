part of 'contacts_cubit.dart';

/// États pour la gestion des contacts
abstract class ContactsState extends Equatable {
  const ContactsState();

  @override
  List<Object?> get props => [];
}

/// État initial
class ContactsInitial extends ContactsState {}

/// Chargement en cours
class ContactsLoading extends ContactsState {}

/// Permission refusée pour accéder aux contacts
class ContactsPermissionDenied extends ContactsState {}

/// Contacts chargés avec succès
class ContactsLoaded extends ContactsState {
  final List<Contact> contacts;
  final List<Contact> filteredContacts;
  final Set<Contact> selectedContacts;

  const ContactsLoaded({
    required this.contacts,
    required this.filteredContacts,
    this.selectedContacts = const {},
  });

  @override
  List<Object?> get props => [contacts, filteredContacts, selectedContacts];

  ContactsLoaded copyWith({
    List<Contact>? contacts,
    List<Contact>? filteredContacts,
    Set<Contact>? selectedContacts,
  }) {
    return ContactsLoaded(
      contacts: contacts ?? this.contacts,
      filteredContacts: filteredContacts ?? this.filteredContacts,
      selectedContacts: selectedContacts ?? this.selectedContacts,
    );
  }
}

/// Erreur lors du chargement des contacts
class ContactsError extends ContactsState {
  final String message;

  const ContactsError(this.message);

  @override
  List<Object?> get props => [message];
}
