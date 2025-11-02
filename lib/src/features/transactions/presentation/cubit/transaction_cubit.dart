import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/shared/entities/wallet.dart';
import 'package:welloo_sdk/src/shared/constants/transaction_limits.dart';

part 'transaction_state.dart';

/// Cubit générique pour les flux de transaction
///
/// Gère le chargement des providers et le traitement des transactions
class TransactionCubit extends Cubit<TransactionState> {
  final ProviderRepository _providerRepo;
  final TransactionType _transactionType;
  final Wallet? _senderWallet;

  // Données collectées pendant le flux
  ProviderMetadata? selectedProvider;
  String? phoneNumber;
  int? amount; // Montant en FCFA (pas en centimes)
  String? additionalData;

  // Contacts sélectionnés avec leurs montants (pour les transferts multi-destinataires)
  final List<Contact> _selectedContacts = [];
  final Map<String, int> _contactAmounts = {}; // phoneNumber -> montant en FCFA

  List<Contact> get selectedContacts => List.unmodifiable(_selectedContacts);
  Map<String, int> get contactAmounts => Map.unmodifiable(_contactAmounts);

  TransactionCubit({
    required ProviderRepository providerRepo,
    required TransactionType transactionType,
    Wallet? senderWallet,
  })  : _providerRepo = providerRepo,
        _transactionType = transactionType,
        _senderWallet = senderWallet,
        super(TransactionInitial());

  TransactionType get transactionType => _transactionType;

  /// Charge les providers qui supportent ce type de transaction
  Future<void> loadProviders() async {
    emit(TransactionLoading());

    try {
      log(
        'TransactionCubit: Loading providers for ${_transactionType.label}',
      );

      // S'assurer que le repo est initialisé
      if (!_providerRepo.isInitialized) {
        await _providerRepo.initialize();
      }

      // Récupérer les providers pour ce type de transaction
      final providers = _providerRepo.getProvidersFor(_transactionType);

      if (providers.isEmpty) {
        emit(
          TransactionError(
            'No providers available for ${_transactionType.label}',
          ),
        );
      } else {
        log('TransactionCubit: Loaded ${providers.length} providers');
        emit(TransactionProvidersLoaded(providers));
      }
    } catch (e) {
      log('TransactionCubit: Failed to load providers: $e');
      emit(TransactionError('Failed to load providers: ${e.toString()}'));
    }
  }

  /// Rafraîchit les providers depuis le backend (force refresh)
  Future<void> refreshProviders() async {
    emit(TransactionLoading());

    try {
      log('TransactionCubit: Refreshing providers');

      // Force refresh depuis le backend
      await _providerRepo.refresh();

      // Récupérer les providers pour ce type de transaction
      final providers = _providerRepo.getProvidersFor(_transactionType);

      if (providers.isEmpty) {
        emit(
          TransactionError(
            'No providers available for ${_transactionType.label}',
          ),
        );
      } else {
        log('TransactionCubit: Refreshed ${providers.length} providers');
        emit(TransactionProvidersLoaded(providers));
      }
    } catch (e) {
      log('TransactionCubit: Failed to refresh providers: $e');
      emit(
        TransactionError('Failed to refresh providers: ${e.toString()}'),
      );
    }
  }

  /// Traite la transaction avec les données collectées
  Future<TransactionResult> process(TransactionRequest request) async {
    emit(TransactionProcessing());

    try {
      log(
        'TransactionCubit: Processing transaction with ${request.providerCode}',
      );

      // Trouver le service provider
      final provider = _providerRepo.findProviderFor(request);

      if (provider == null) {
        throw Exception(
          'No provider found to handle ${request.runtimeType} for ${request.providerCode}',
        );
      }

      // Traiter la transaction
      final result = await provider.process(request);

      log(
        'TransactionCubit: Transaction completed with status ${result.status}',
      );
      emit(TransactionSuccess(result));

      return result;
    } catch (e) {
      log('TransactionCubit: Transaction failed: $e');
      emit(TransactionError('Transaction failed: ${e.toString()}'));
      rethrow;
    }
  }

  /// Définir le provider sélectionné
  void selectProvider(ProviderMetadata provider) {
    selectedProvider = provider;
    log('TransactionCubit: Selected provider ${provider.displayName}');
  }

  /// Définir le numéro de téléphone
  void setPhoneNumber(String phone) {
    phoneNumber = phone;
    log('TransactionCubit: Set phone number');
  }

  /// Définir le montant
  void setAmount(int value) {
    amount = value;
    log('TransactionCubit: Set amount $value');
  }

  /// Définir des données additionnelles (optionnel)
  void setAdditionalData(String data) {
    additionalData = data;
    log('TransactionCubit: Set additional data');
  }

  /// Définir les contacts sélectionnés pour transfert multi-destinataires
  void setSelectedContacts(List<Contact> contacts) {
    _selectedContacts.clear();
    _selectedContacts.addAll(contacts);
    log('TransactionCubit: Set ${contacts.length} selected contacts');
  }

  /// Définir le montant pour un contact spécifique
  void setContactAmount(String phoneNumber, int amount) {
    _contactAmounts[phoneNumber] = amount;
    log('TransactionCubit: Set amount for contact $phoneNumber');
  }

  /// Récupérer le montant pour un contact spécifique
  int? getContactAmount(String phoneNumber) {
    return _contactAmounts[phoneNumber];
  }

  /// Supprimer un contact des contacts sélectionnés
  void removeContact(Contact contact) {
    _selectedContacts.remove(contact);
    _contactAmounts.remove(contact.phoneNumber);
    log('TransactionCubit: Removed contact ${contact.phoneNumber}');

    // Mettre à jour phoneNumber et additionalData si nécessaire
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
  }

  /// Vérifier si tous les contacts ont des montants définis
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

  /// Réinitialiser l'état du cubit
  void reset() {
    selectedProvider = null;
    phoneNumber = null;
    amount = null;
    additionalData = null;
    _selectedContacts.clear();
    _contactAmounts.clear();
    emit(TransactionInitial());
    log('TransactionCubit: Reset');
  }

  /// Valider les données collectées
  bool validate() {
    if (selectedProvider == null) {
      emit(const TransactionError('Please select a provider'));
      return false;
    }

    if (phoneNumber == null || phoneNumber!.isEmpty) {
      emit(const TransactionError('Please enter phone number'));
      return false;
    }

    if (amount == null || amount! <= 0) {
      emit(const TransactionError('Please enter valid amount'));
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
      log('TransactionCubit: No wallet provided, skipping balance check');
      return true;
    }

    final balance = _senderWallet.solde;

    log(
      'TransactionCubit: Validating balance - Amount: $amountInFcfa FCFA, Balance: $balance FCFA',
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
      log('TransactionCubit: No wallet provided, skipping balance check');
      return true;
    }

    // Calculer le montant total
    int totalAmountInFcfa = 0;
    for (final contact in _selectedContacts) {
      final contactAmount = _contactAmounts[contact.phoneNumber];
      if (contactAmount != null && contactAmount > 0) {
        totalAmountInFcfa += contactAmount;
      }
    }

    final balance = _senderWallet.solde;

    log(
      'TransactionCubit: Validating multi-transfer balance - Total: $totalAmountInFcfa FCFA, Balance: $balance FCFA',
    );

    return totalAmountInFcfa <= balance;
  }

  /// Récupérer le message d'erreur pour solde insuffisant
  String getInsufficientBalanceMessage() {
    if (_senderWallet == null) return 'Solde inconnu';

    return 'Solde insuffisant. Solde disponible: ${_senderWallet.solde.toStringAsFixed(0)} F CFA';
  }
}
