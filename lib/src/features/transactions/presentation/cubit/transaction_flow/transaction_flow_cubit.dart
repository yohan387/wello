import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/constants/transaction_limits.dart';

class TransactionFlowState {
  final ProviderMetadata? selectedProvider;
  final String? phoneNumber;
  final int? amount;
  final String? additionalData;
  final List<Contact> selectedContacts;
  final Map<String, int> contactAmounts;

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

  void selectProvider(ProviderMetadata provider) {
    emit(state.copyWith(selectedProvider: provider));
    log('TransactionFlowCubit: Selected provider ${provider.displayName}');
  }

  void setPhoneNumber(String phone) {
    emit(state.copyWith(phoneNumber: phone));
    log('TransactionFlowCubit: Set phone number');
  }

  void setAmount(int value) {
    emit(state.copyWith(amount: value));
    log('TransactionFlowCubit: Set amount $value');
  }

  void setAdditionalData(String data) {
    emit(state.copyWith(additionalData: data));
    log('TransactionFlowCubit: Set additional data');
  }

  void setSelectedContacts(List<Contact> contacts) {
    emit(state.copyWith(selectedContacts: List.from(contacts)));
    log('TransactionFlowCubit: Set ${contacts.length} selected contacts');
  }

  void addContact(Contact contact) {
    final updatedContacts = List<Contact>.from(state.selectedContacts);
    if (!updatedContacts.contains(contact)) {
      updatedContacts.add(contact);
      emit(state.copyWith(selectedContacts: updatedContacts));
      log('TransactionFlowCubit: Added contact ${contact.phoneNumber}');
    }
  }

  void setContactAmount(String phoneNumber, int amount) {
    final updatedAmounts = Map<String, int>.from(state.contactAmounts);
    updatedAmounts[phoneNumber] = amount;
    emit(state.copyWith(contactAmounts: updatedAmounts));
    log('TransactionFlowCubit: Set amount for contact $phoneNumber');
  }

  int? getContactAmount(String phoneNumber) {
    return state.contactAmounts[phoneNumber];
  }

  void removeContact(Contact contact) {
    final updatedContacts = List<Contact>.from(state.selectedContacts);
    updatedContacts.remove(contact);

    final updatedAmounts = Map<String, int>.from(state.contactAmounts);
    updatedAmounts.remove(contact.phoneNumber);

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

  bool validateAmountLimit(int amountInFcfa) {
    return amountInFcfa <= MAX_TRANSACTION_AMOUNT_FCFA;
  }

  bool validateBalance(int amountInFcfa) {
    if (_transactionType != TransactionType.transfer) {
      return true;
    }

    if (_senderWallet == null) {
      log('TransactionFlowCubit: No wallet provided, skipping balance check');
      return true;
    }

    final balance = _senderWallet.solde;
    log('TransactionFlowCubit: Validating balance - Amount: $amountInFcfa FCFA, Balance: $balance FCFA');

    return amountInFcfa <= balance;
  }

  bool validateMultiTransferBalance() {
    if (_transactionType != TransactionType.transfer) {
      return true;
    }

    if (_senderWallet == null) {
      log('TransactionFlowCubit: No wallet provided, skipping balance check');
      return true;
    }

    int totalAmountInFcfa = 0;
    for (final contact in state.selectedContacts) {
      final contactAmount = state.contactAmounts[contact.phoneNumber];
      if (contactAmount != null && contactAmount > 0) {
        totalAmountInFcfa += contactAmount;
      }
    }

    final balance = _senderWallet.solde;
    log('TransactionFlowCubit: Validating multi-transfer balance - Total: $totalAmountInFcfa FCFA, Balance: $balance FCFA');

    return totalAmountInFcfa <= balance;
  }

  String getInsufficientBalanceMessage() {
    if (_senderWallet == null) return 'Solde inconnu';

    return 'Solde insuffisant. Solde disponible: ${_senderWallet.solde.toStringAsFixed(0)} F CFA';
  }

  void reset() {
    emit(const TransactionFlowState());
    log('TransactionFlowCubit: Reset');
  }
}
