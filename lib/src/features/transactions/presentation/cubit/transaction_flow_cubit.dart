import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/constants/transaction_limits.dart';

/// État du flow de transaction (simple data holder, pas de states complexes)
class TransactionFlowState {
  final ProviderMetadata? selectedProvider;
  final String? phoneNumber;
  final int? amount; // Montant en FCFA
  final String? additionalData;
  final List<Contact> selectedContacts;
  final Map<String, int> contactAmounts; // phoneNumber -> montant en FCFA

  const TransactionFlowState({
    this.selectedProvider,
    this.phoneNumber,
    this.amount,
    this.additionalData,
    this.selectedContacts = const [],
    this.contactAmounts = const {},
  });

  TransactionFlowState copyWith({
    ProviderMetadata? selectedProvider,
    String? phoneNumber,
    int? amount,
    String? additionalData,
    List<Contact>? selectedContacts,
    Map<String, int>? contactAmounts,
  }) {
    return TransactionFlowState(
      selectedProvider: selectedProvider ?? this.selectedProvider,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      amount: amount ?? this.amount,
      additionalData: additionalData ?? this.additionalData,
      selectedContacts: selectedContacts ?? this.selectedContacts,
      contactAmounts: contactAmounts ?? this.contactAmounts,
    );
  }
}

/// Cubit pour gérer le flow et maintenir les données saisies/sélectionnées
class TransactionFlowCubit extends Cubit<TransactionFlowState> {
  final TransactionType _transactionType;
  final Wallet? _senderWallet;

  TransactionFlowCubit({
    required TransactionType transactionType,
    Wallet? senderWallet,
  })  : _transactionType = transactionType,
        _senderWallet = senderWallet,
        super(const TransactionFlowState());

  TransactionType get transactionType => _transactionType;
  ProviderMetadata? get selectedProvider => state.selectedProvider;
  String? get phoneNumber => state.phoneNumber;
  int? get amount => state.amount;
  String? get additionalData => state.additionalData;
  List<Contact> get selectedContacts => state.selectedContacts;
  Map<String, int> get contactAmounts => state.contactAmounts;

  /// Définir le provider sélectionné
  void selectProvider(ProviderMetadata provider) {
    emit(state.copyWith(selectedProvider: provider));
    log('TransactionFlowCubit: Selected provider ${provider.displayName}');
  }

  /// Définir le numéro de téléphone
  void setPhoneNumber(String phone) {
    emit(state.copyWith(phoneNumber: phone));
    log('TransactionFlowCubit: Set phone number');
  }

  /// Définir le montant
  void setAmount(int value) {
    emit(state.copyWith(amount: value));
    log('TransactionFlowCubit: Set amount $value');
  }

  /// Définir des données additionnelles (optionnel)
  void setAdditionalData(String data) {
    emit(state.copyWith(additionalData: data));
    log('TransactionFlowCubit: Set additional data');
  }

  /// Définir les contacts sélectionnés pour transfert multi-destinataires
  void setSelectedContacts(List<Contact> contacts) {
    emit(state.copyWith(selectedContacts: List.from(contacts)));
    log('TransactionFlowCubit: Set ${contacts.length} selected contacts');
  }

  /// Ajouter un contact aux contacts sélectionnés
  void addContact(Contact contact) {
    final updatedContacts = List<Contact>.from(state.selectedContacts);
    if (!updatedContacts.contains(contact)) {
      updatedContacts.add(contact);
      emit(state.copyWith(selectedContacts: updatedContacts));
      log('TransactionFlowCubit: Added contact ${contact.phoneNumber}');
    }
  }

  /// Définir le montant pour un contact spécifique
  void setContactAmount(String phoneNumber, int amount) {
    final updatedAmounts = Map<String, int>.from(state.contactAmounts);
    updatedAmounts[phoneNumber] = amount;
    emit(state.copyWith(contactAmounts: updatedAmounts));
    log('TransactionFlowCubit: Set amount for contact $phoneNumber');
  }

  /// Récupérer le montant pour un contact spécifique
  int? getContactAmount(String phoneNumber) {
    return state.contactAmounts[phoneNumber];
  }

  /// Supprimer un contact des contacts sélectionnés
  void removeContact(Contact contact) {
    final updatedContacts = List<Contact>.from(state.selectedContacts);
    updatedContacts.remove(contact);

    final updatedAmounts = Map<String, int>.from(state.contactAmounts);
    updatedAmounts.remove(contact.phoneNumber);

    // Mettre à jour phoneNumber et additionalData si nécessaire
    String? newPhoneNumber = state.phoneNumber;
    String? newAdditionalData = state.additionalData;

    if (updatedContacts.isEmpty) {
      newPhoneNumber = '';
      newAdditionalData = '';
    } else if (updatedContacts.length == 1) {
      newPhoneNumber = updatedContacts.first.phoneNumber;
      newAdditionalData = '';
    } else {
      newPhoneNumber = updatedContacts.first.phoneNumber;
      final phoneNumbers = updatedContacts.map((c) => c.phoneNumber).toList();
      newAdditionalData = phoneNumbers.join(',');
    }

    emit(state.copyWith(
      selectedContacts: updatedContacts,
      contactAmounts: updatedAmounts,
      phoneNumber: newPhoneNumber,
      additionalData: newAdditionalData,
    ));

    log('TransactionFlowCubit: Removed contact ${contact.phoneNumber}');
  }

  /// Vérifier si tous les contacts ont des montants définis
  bool allContactsHaveAmounts() {
    if (state.selectedContacts.isEmpty) return false;
    for (final contact in state.selectedContacts) {
      if (state.contactAmounts[contact.phoneNumber] == null ||
          state.contactAmounts[contact.phoneNumber]! <= 0) {
        return false;
      }
    }
    return true;
  }

  /// Valider les données collectées
  bool validate() {
    if (state.selectedProvider == null) {
      log('TransactionFlowCubit: Validation failed - No provider selected');
      return false;
    }

    if (state.phoneNumber == null || state.phoneNumber!.isEmpty) {
      log('TransactionFlowCubit: Validation failed - No phone number');
      return false;
    }

    if (state.amount == null || state.amount! <= 0) {
      log('TransactionFlowCubit: Validation failed - Invalid amount');
      return false;
    }

    return true;
  }

  /// Valider le montant par rapport à la limite maximum (1M FCFA)
  bool validateAmountLimit(int amountInFcfa) {
    return amountInFcfa <= MAX_TRANSACTION_AMOUNT_FCFA;
  }

  /// Valider le montant d'une transaction unique par rapport au solde du wallet
  /// Retourne true si le solde est suffisant ou si le wallet n'est pas disponible
  bool validateBalance(int amountInFcfa) {
    // Passer la validation pour les transactions non-transfert (dépôt, paiement)
    if (_transactionType != TransactionType.transfer) {
      return true;
    }

    // Passer la validation si wallet non fourni
    if (_senderWallet == null) {
      log('TransactionFlowCubit: No wallet provided, skipping balance check');
      return true;
    }

    final balance = _senderWallet.solde;

    log(
      'TransactionFlowCubit: Validating balance - Amount: $amountInFcfa FCFA, Balance: $balance FCFA',
    );

    return amountInFcfa <= balance;
  }

  /// Valider le montant total pour multi-transfert par rapport au solde du wallet
  /// Retourne true si le solde total est suffisant ou si le wallet n'est pas disponible
  bool validateMultiTransferBalance() {
    // Passer la validation pour les transactions non-transfert
    if (_transactionType != TransactionType.transfer) {
      return true;
    }

    // Passer la validation si wallet non fourni
    if (_senderWallet == null) {
      log('TransactionFlowCubit: No wallet provided, skipping balance check');
      return true;
    }

    // Calculer le montant total
    int totalAmountInFcfa = 0;
    for (final contact in state.selectedContacts) {
      final contactAmount = state.contactAmounts[contact.phoneNumber];
      if (contactAmount != null && contactAmount > 0) {
        totalAmountInFcfa += contactAmount;
      }
    }

    final balance = _senderWallet.solde;

    log(
      'TransactionFlowCubit: Validating multi-transfer balance - Total: $totalAmountInFcfa FCFA, Balance: $balance FCFA',
    );

    return totalAmountInFcfa <= balance;
  }

  /// Récupérer le message d'erreur pour solde insuffisant
  String getInsufficientBalanceMessage() {
    if (_senderWallet == null) return 'Solde inconnu';

    return 'Solde insuffisant. Solde disponible: ${_senderWallet.solde.toStringAsFixed(0)} F CFA';
  }

  /// Réinitialiser l'état du cubit
  void reset() {
    emit(const TransactionFlowState());
    log('TransactionFlowCubit: Reset');
  }
}
