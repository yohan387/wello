import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/constants/transaction_limits.dart';

class TransactionFlowState extends Equatable {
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

  @override
  List<Object?> get props => [
    selectedProvider,
    phoneNumber,
    amount,
    additionalData,
    selectedContacts,
    contactAmounts,
  ];
}

class TransactionFlowCubit extends Cubit<TransactionFlowState> {
  final TransactionType _transactionType;
  Wallet? _senderWallet;

  TransactionFlowCubit({
    required TransactionType transactionType,
    Wallet? senderWallet,
  }) : _transactionType = transactionType,
       _senderWallet = senderWallet,
       super(const TransactionFlowState());

  TransactionType get transactionType => _transactionType;
  ProviderMetadata? get selectedProvider => state.selectedProvider;
  String? get phoneNumber => state.phoneNumber;
  int? get amount => state.amount;
  String? get additionalData => state.additionalData;
  List<Contact> get selectedContacts => state.selectedContacts;
  Map<String, int> get contactAmounts => state.contactAmounts;
  Wallet? get senderWallet => _senderWallet;

  void updateWallet(Wallet wallet) {
    _senderWallet = wallet;
  }

  void selectProvider(ProviderMetadata provider) {
    emit(state.copyWith(selectedProvider: provider));
  }

  void setPhoneNumber(String phone) {
    emit(state.copyWith(phoneNumber: phone));
  }

  void setAmount(int value) {
    emit(state.copyWith(amount: value));
  }

  void setAdditionalData(String data) {
    emit(state.copyWith(additionalData: data));
  }

  void setSelectedContacts(List<Contact> contacts) {
    emit(state.copyWith(selectedContacts: List.from(contacts)));
  }

  void addContact(Contact contact) {
    final updatedContacts = List<Contact>.from(state.selectedContacts);
    if (!updatedContacts.contains(contact)) {
      updatedContacts.add(contact);
      emit(state.copyWith(selectedContacts: updatedContacts));
    }
  }

  void setContactAmount(String phoneNumber, int amount) {
    final updatedAmounts = Map<String, int>.from(state.contactAmounts);
    updatedAmounts[phoneNumber] = amount;
    emit(state.copyWith(contactAmounts: updatedAmounts));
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

    emit(
      state.copyWith(
        selectedContacts: updatedContacts,
        contactAmounts: updatedAmounts,
        phoneNumber: newPhoneNumber,
        additionalData: newAdditionalData,
      ),
    );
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
      return false;
    }

    if (state.phoneNumber == null || state.phoneNumber!.isEmpty) {
      return false;
    }

    if (state.amount == null || state.amount! <= 0) {
      return false;
    }

    return true;
  }

  bool validateAmountLimit(int amount) {
    return amount <= MAX_TRANSACTION_AMOUNT_FCFA;
  }

  bool validateBalance(int amount) {
    if (_transactionType != TransactionType.transfer) {
      return true;
    }

    if (_senderWallet == null) {
      return true;
    }

    final balance = _senderWallet!.solde;

    return amount <= balance;
  }

  bool validateMultiTransferBalance() {
    if (_transactionType != TransactionType.transfer) {
      return true;
    }

    if (_senderWallet == null) {
      return true;
    }

    int totalAmount = 0;
    for (final contact in state.selectedContacts) {
      final contactAmount = state.contactAmounts[contact.phoneNumber];
      if (contactAmount != null && contactAmount > 0) {
        totalAmount += contactAmount;
      }
    }

    final balance = _senderWallet!.solde;

    print(
      '💰 DEBUG validateMultiTransferBalance: totalAmount=$totalAmount, balance=$balance, contactAmounts=${state.contactAmounts}',
    );

    return totalAmount <= balance;
  }

  String getInsufficientBalanceMessage() {
    if (_senderWallet == null) return 'Solde inconnu';

    return 'Solde insuffisant. Solde disponible: ${_senderWallet!.solde.toStringAsFixed(0)} F CFA';
  }

  void reset() {
    emit(const TransactionFlowState());
  }
}
