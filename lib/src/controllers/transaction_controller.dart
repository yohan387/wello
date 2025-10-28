import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:welloo_sdk/src/models/provider_metadata.dart';
import 'package:welloo_sdk/src/models/transaction_request.dart';
import 'package:welloo_sdk/src/models/transaction_result.dart';
import 'package:welloo_sdk/src/models/transaction_type.dart';
import 'package:welloo_sdk/src/services/provider_registry.dart';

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
  final ProviderRegistry _registry;
  final TransactionType _transactionType;

  // Current state
  TransactionState _state = const TransactionInitial();
  TransactionState get state => _state;

  // Collected data during flow
  ProviderMetadata? selectedProvider;
  String? phoneNumber;
  int? amount;

  // Additional metadata
  String? additionalData;

  TransactionController({
    required ProviderRegistry registry,
    required TransactionType transactionType,
  }) : _registry = registry,
       _transactionType = transactionType;

  TransactionType get transactionType => _transactionType;

  /// Load providers that support this transaction type
  Future<void> loadProviders({String? accessToken}) async {
    _setState(const TransactionLoading());

    try {
      log(
        'TransactionController: Loading providers for ${_transactionType.label}',
      );

      // Ensure registry is initialized
      if (!_registry.isInitialized) {
        await _registry.initialize(accessToken: accessToken);
      }

      // Get providers for this transaction type
      final providers = _registry.getProvidersFor(_transactionType);

      if (providers.isEmpty) {
        _setState(
          TransactionError(
            'No providers available for ${_transactionType.label}',
          ),
        );
      } else {
        log('TransactionController: Loaded ${providers.length} providers');
        _setState(TransactionProvidersLoaded(providers));
      }
    } catch (e) {
      log('TransactionController: Failed to load providers: $e');
      _setState(TransactionError('Failed to load providers: ${e.toString()}'));
    }
  }

  /// Process the transaction with collected data
  Future<TransactionResult> process(TransactionRequest request) async {
    _setState(const TransactionProcessing());

    try {
      log(
        'TransactionController: Processing transaction with ${request.providerCode}',
      );

      // Find provider service
      final provider = _registry.findProviderFor(request);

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
      _setState(TransactionSuccess(result));

      return result;
    } catch (e) {
      log('TransactionController: Transaction failed: $e');
      _setState(TransactionError('Transaction failed: ${e.toString()}'));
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

  /// Reset controller state
  void reset() {
    selectedProvider = null;
    phoneNumber = null;
    amount = null;
    additionalData = null;
    _setState(const TransactionInitial());
    log('TransactionController: Reset');
  }

  /// Validate collected data
  bool validate() {
    if (selectedProvider == null) {
      _setState(const TransactionError('Please select a provider'));
      return false;
    }

    if (phoneNumber == null || phoneNumber!.isEmpty) {
      _setState(const TransactionError('Please enter phone number'));
      return false;
    }

    if (amount == null || amount! <= 0) {
      _setState(const TransactionError('Please enter valid amount'));
      return false;
    }

    return true;
  }

  void _setState(TransactionState newState) {
    _state = newState;
    notifyListeners();
  }

  @override
  void dispose() {
    log('TransactionController: Disposed');
    super.dispose();
  }
}
