import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/constants/transaction_limits.dart';

/// State for transaction flow
sealed class TransactionState {
  const TransactionState();
}

class TransactionInitial extends TransactionState {
  const TransactionInitial();
}

class TransactionLoading extends TransactionState {
  const TransactionLoading();
}

class TransactionProvidersLoaded extends TransactionState {
  final List<ProviderMetadata> providers;

  const TransactionProvidersLoaded(this.providers);
}

class TransactionProcessing extends TransactionState {
  const TransactionProcessing();
}

class TransactionSuccess extends TransactionState {
  final TransactionResult result;

  const TransactionSuccess(this.result);
}

class TransactionError extends TransactionState {
  final String message;

  const TransactionError(this.message);
}

/// Generic controller for transaction flows
class TransactionController extends ChangeNotifier {
  final ProviderRepository _providerRepo;
  final TransactionType _transactionType;
  final Wallet? _senderWallet;

  // Current state
  TransactionState _state = const TransactionInitial();
  TransactionState get state => _state;

  // Collected data during flow
  ProviderMetadata? selectedProvider;
  String? phoneNumber;
  int? amount; // Amount in FCFA (not cents)

  // Additional metadata
  String? additionalData;

  // Selected contacts with their amounts (for multi-recipient transfers)
  final List<Contact> _selectedContacts = [];
  final Map<String, int> _contactAmounts = {}; // phoneNumber -> amount in FCFA

  List<Contact> get selectedContacts => List.unmodifiable(_selectedContacts);
  Map<String, int> get contactAmounts => Map.unmodifiable(_contactAmounts);

  TransactionController({
    required ProviderRepository providerRepo,
    required TransactionType transactionType,
    Wallet? senderWallet,
  }) : _providerRepo = providerRepo,
       _transactionType = transactionType,
       _senderWallet = senderWallet;

  TransactionType get transactionType => _transactionType;

  /// Load providers that support this transaction type
  Future<void> loadProviders() async {
    setState(const TransactionLoading());

    try {
      log(
        'TransactionController: Loading providers for ${_transactionType.label}',
      );

      // Ensure _providerRepo is initialized
      if (!_providerRepo.isInitialized) {
        await _providerRepo.initialize();
      }

      // Get providers for this transaction type
      final providers = _providerRepo.getProvidersFor(_transactionType);

      if (providers.isEmpty) {
        setState(
          TransactionError(
            'No providers available for ${_transactionType.label}',
          ),
        );
      } else {
        log('TransactionController: Loaded ${providers.length} providers');
        setState(TransactionProvidersLoaded(providers));
      }
    } catch (e) {
      log('TransactionController: Failed to load providers: $e');
      setState(TransactionError('Failed to load providers: ${e.toString()}'));
    }
  }

  /// Refresh providers from backend (force refresh)
  Future<void> refreshProviders() async {
    setState(const TransactionLoading());

    try {
      log('TransactionController: Refreshing providers');

      // Force refresh from backend
      await _providerRepo.refresh();

      // Get providers for this transaction type
      final providers = _providerRepo.getProvidersFor(_transactionType);

      if (providers.isEmpty) {
        setState(
          TransactionError(
            'No providers available for ${_transactionType.label}',
          ),
        );
      } else {
        log('TransactionController: Refreshed ${providers.length} providers');
        setState(TransactionProvidersLoaded(providers));
      }
    } catch (e) {
      log('TransactionController: Failed to refresh providers: $e');
      setState(
        TransactionError('Failed to refresh providers: ${e.toString()}'),
      );
    }
  }

  /// Process the transaction with collected data
  Future<TransactionResult> process(TransactionRequest request) async {
    setState(const TransactionProcessing());

    try {
      log(
        'TransactionController: Processing transaction with ${request.providerCode}',
      );

      // Find provider service
      final provider = _providerRepo.findProviderFor(request);

      if (provider == null) {
        throw Exception(
          'No provider found to handle ${request.runtimeType} for ${request.providerCode}',
        );
      }

      // Process transaction
      final result = await provider.process(request);

      log(
        'TransactionController: Transaction completed with status ${result.status}',
      );
      setState(TransactionSuccess(result));

      return result;
    } catch (e) {
      log('TransactionController: Transaction failed: $e');
      setState(TransactionError('Transaction failed: ${e.toString()}'));
      rethrow;
    }
  }

  /// Set selected provider
  void selectProvider(ProviderMetadata provider) {
    selectedProvider = provider;
    log('TransactionController: Selected provider ${provider.displayName}');
    notifyListeners();
  }

  /// Set phone number
  void setPhoneNumber(String phone) {
    phoneNumber = phone;
    log('TransactionController: Set phone number');
    notifyListeners();
  }

  /// Set amount
  void setAmount(int value) {
    amount = value;
    log('TransactionController: Set amount $value');
    notifyListeners();
  }

  /// Set additional data (optional)
  void setAdditionalData(String data) {
    additionalData = data;
    log('TransactionController: Set additional data');
    notifyListeners();
  }

  /// Set selected contacts for multi-recipient transfer
  void setSelectedContacts(List<Contact> contacts) {
    _selectedContacts.clear();
    _selectedContacts.addAll(contacts);
    log('TransactionController: Set ${contacts.length} selected contacts');
    notifyListeners();
  }

  /// Set amount for a specific contact
  void setContactAmount(String phoneNumber, int amount) {
    _contactAmounts[phoneNumber] = amount;
    log('TransactionController: Set amount for contact $phoneNumber');
    notifyListeners();
  }

  /// Get amount for a specific contact
  int? getContactAmount(String phoneNumber) {
    return _contactAmounts[phoneNumber];
  }

  /// Remove a contact from selected contacts
  void removeContact(Contact contact) {
    _selectedContacts.remove(contact);
    _contactAmounts.remove(contact.phoneNumber);
    log('TransactionController: Removed contact ${contact.phoneNumber}');

    // Update phone number and additional data if needed
    if (_selectedContacts.isEmpty) {
      phoneNumber = '';
      additionalData = '';
    } else if (_selectedContacts.length == 1) {
      phoneNumber = _selectedContacts.first.phoneNumber;
      additionalData = '';
    } else {
      phoneNumber = _selectedContacts.first.phoneNumber;
      final phoneNumbers = _selectedContacts.map((c) => c.phoneNumber).toList();
      additionalData = phoneNumbers.join(',');
    }

    notifyListeners();
  }

  /// Check if all contacts have amounts set
  bool allContactsHaveAmounts() {
    if (_selectedContacts.isEmpty) return false;
    for (final contact in _selectedContacts) {
      if (_contactAmounts[contact.phoneNumber] == null ||
          _contactAmounts[contact.phoneNumber]! <= 0) {
        return false;
      }
    }
    return true;
  }

  /// Reset controller state
  void reset() {
    selectedProvider = null;
    phoneNumber = null;
    amount = null;
    additionalData = null;
    _selectedContacts.clear();
    _contactAmounts.clear();
    setState(const TransactionInitial());
    log('TransactionController: Reset');
  }

  /// Validate collected data
  bool validate() {
    if (selectedProvider == null) {
      setState(const TransactionError('Please select a provider'));
      return false;
    }

    if (phoneNumber == null || phoneNumber!.isEmpty) {
      setState(const TransactionError('Please enter phone number'));
      return false;
    }

    if (amount == null || amount! <= 0) {
      setState(const TransactionError('Please enter valid amount'));
      return false;
    }

    return true;
  }

  /// Validate amount against maximum limit (1M FCFA)
  bool validateAmountLimit(int amountInFcfa) {
    return amountInFcfa <= MAX_TRANSACTION_AMOUNT_FCFA;
  }

  /// Validate single transaction amount against wallet balance
  /// Returns true if balance is sufficient or wallet is not available
  bool validateBalance(int amountInFcfa) {
    // Skip validation for non-transfer transactions (deposit, payment)
    if (_transactionType != TransactionType.transfer) {
      return true;
    }

    // Skip validation if wallet not provided
    if (_senderWallet == null) {
      log('TransactionController: No wallet provided, skipping balance check');
      return true;
    }

    final balance = _senderWallet.solde;

    log(
      'TransactionController: Validating balance - Amount: $amountInFcfa FCFA, Balance: $balance FCFA',
    );

    return amountInFcfa <= balance;
  }

  /// Validate total amount for multi-transfer against wallet balance
  /// Returns true if total balance is sufficient or wallet is not available
  bool validateMultiTransferBalance() {
    // Skip validation for non-transfer transactions
    if (_transactionType != TransactionType.transfer) {
      return true;
    }

    // Skip validation if wallet not provided
    if (_senderWallet == null) {
      log('TransactionController: No wallet provided, skipping balance check');
      return true;
    }

    // Calculate total amount
    int totalAmountInFcfa = 0;
    for (final contact in _selectedContacts) {
      final contactAmount = _contactAmounts[contact.phoneNumber];
      if (contactAmount != null && contactAmount > 0) {
        totalAmountInFcfa += contactAmount;
      }
    }

    final balance = _senderWallet.solde;

    log(
      'TransactionController: Validating multi-transfer balance - Total: $totalAmountInFcfa FCFA, Balance: $balance FCFA',
    );

    return totalAmountInFcfa <= balance;
  }

  /// Get error message for insufficient balance
  String getInsufficientBalanceMessage() {
    if (_senderWallet == null) return 'Solde inconnu';

    return 'Solde insuffisant. Solde disponible: ${_senderWallet.solde.toStringAsFixed(0)} F CFA';
  }

  /// Set the current state and notify listeners
  ///
  /// Protected method that can be accessed by subclasses
  @protected
  void setTransactionState(TransactionState newState) {
    _state = newState;
    notifyListeners();
  }

  // Deprecated: Use setTransactionState instead
  void setState(TransactionState newState) => setTransactionState(newState);

  @override
  void dispose() {
    log('TransactionController: Disposed');
    super.dispose();
  }
}
