import 'dart:developer';

import 'package:welloo_sdk/src/features/authentication/data/auth_local_storage_service.dart';
import 'package:welloo_sdk/src/features/providers/datasources/providers_remote_data_source.dart';
import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/providers/services/_provider_service_interface.dart';

/// Registry for discovering and managing provider services
class ProviderRepository {
  final ProvidersRemoteDataSource _providersRemoteDataSource;
  final AuthLocalStorageService _authStorage;
  final List<IProviderService> _availableImplementations;

  // Registered providers (code -> service)
  final Map<String, IProviderService> _providers = {};

  bool _initialized = false;

  ProviderRepository({
    required ProvidersRemoteDataSource providersRemoteDataSource,
    required AuthLocalStorageService authStorage,
    required List<IProviderService> availableImplementations,
  }) : _providersRemoteDataSource = providersRemoteDataSource,
       _authStorage = authStorage,
       _availableImplementations = availableImplementations;

  bool get isInitialized => _initialized;

  /// Get access token from storage
  Future<String> _getAccessToken() async {
    final token = await _authStorage.getAccessToken();
    return token ?? '';
  }

  /// Initialize registry by fetching providers from backend
  /// and matching with local implementations
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      log('ProviderRepository: Initializing...');

      // Get access token from storage
      final accessToken = await _getAccessToken();

      // Fetch providers from backend for all transaction types
      final backendProviders = await _fetchAllProviders(accessToken);

      log(
        'ProviderRepository: Found ${backendProviders.length} providers from backend',
      );

      // Match backend providers with local implementations
      for (var backendMetadata in backendProviders) {
        // Try to find matching implementation
        IProviderService? implementation;
        try {
          implementation = _availableImplementations.firstWhere(
            (impl) => impl.metadata.code == backendMetadata.code,
          );
        } catch (e) {
          // No matching implementation found
          implementation = null;
        }

        if (implementation != null) {
          // Merge backend metadata with local implementation
          final mergedMetadata = _mergeMetadata(
            implementation.metadata,
            backendMetadata,
          );

          // Create a new service instance with merged metadata
          _providers[backendMetadata.code] = _wrapWithMetadata(
            implementation,
            mergedMetadata,
          );

          log(
            'ProviderRepository: Registered ${backendMetadata.displayName} '
            'with capabilities: ${mergedMetadata.capabilities}',
          );
        } else {
          log(
            'ProviderRepository: No implementation found for ${backendMetadata.displayName}',
          );
        }
      }

      _initialized = true;
      log(
        'ProviderRepository: Initialized with ${_providers.length} providers',
      );
    } catch (e) {
      log('ProviderRepository: Initialization failed: $e');
      rethrow;
    }
  }

  /// Get all providers that support a specific transaction type
  List<ProviderMetadata> getProvidersFor(TransactionType type) {
    if (!_initialized) {
      throw StateError('ProviderRepository not initialized');
    }

    return _providers.values
        .where((provider) => provider.metadata.supports(type))
        .where((provider) => provider.metadata.isAvailable)
        .map((provider) => provider.metadata)
        .toList()
      ..sort((a, b) {
        // Sort: available first, then by name
        if (a.isAvailable == b.isAvailable) {
          return a.displayName.compareTo(b.displayName);
        }
        return a.isAvailable ? -1 : 1;
      });
  }

  /// Find provider that can handle a specific request
  IProviderService? findProviderFor(TransactionRequest request) {
    try {
      return _providers.values.firstWhere(
        (provider) => provider.canHandle(request),
      );
    } catch (e) {
      // No provider can handle this request
      return null;
    }
  }

  /// Force refresh provider data from backend
  Future<void> refresh() async {
    log('ProviderRepository: Manual refresh requested');
    _initialized = false;
    _providers.clear();
    await initialize();
  }

  // Private helper methods

  Future<List<ProviderMetadata>> _fetchAllProviders(String? token) async {
    final allProviders = <ProviderMetadata>[];

    // Fetch providers for each transaction type
    for (var type in TransactionType.values) {
      try {
        final providers = await _providersRemoteDataSource.getProvidersMetaData(
          token: token ?? '',
          transactionType: type,
        );
        allProviders.addAll(providers);
      } catch (e) {
        log(
          'ProviderRepository: Failed to fetch providers for ${type.label}: $e',
        );
      }
    }

    // Remove duplicates (same provider for multiple types)
    final uniqueProviders = <String, ProviderMetadata>{};
    for (var provider in allProviders) {
      if (uniqueProviders.containsKey(provider.code)) {
        // Merge capabilities
        final existing = uniqueProviders[provider.code]!;
        uniqueProviders[provider.code] = existing.copyWith(
          capabilities: {...existing.capabilities, ...provider.capabilities},
        );
      } else {
        uniqueProviders[provider.code] = provider;
      }
    }

    return uniqueProviders.values.toList();
  }

  ProviderMetadata _mergeMetadata(
    ProviderMetadata local,
    ProviderMetadata remote,
  ) {
    // Remote metadata takes precedence for most fields
    // Local metadata provides capabilities if remote doesn't specify
    return remote.copyWith(
      capabilities: remote.capabilities.isNotEmpty
          ? remote.capabilities
          : local.capabilities,
    );
  }

  IProviderService _wrapWithMetadata(
    IProviderService service,
    ProviderMetadata metadata,
  ) {
    // Wrap the service with updated metadata from backend
    return _ProviderServiceWrapper(service: service, updatedMetadata: metadata);
  }

  /// Clear the registry (useful for testing)
  void clear() {
    _providers.clear();
    _initialized = false;
  }
}

/// Wrapper class that overrides a provider service's metadata
/// with updated data from the backend
class _ProviderServiceWrapper implements IProviderService {
  final IProviderService _service;
  final ProviderMetadata _updatedMetadata;

  _ProviderServiceWrapper({
    required IProviderService service,
    required ProviderMetadata updatedMetadata,
  }) : _service = service,
       _updatedMetadata = updatedMetadata;

  @override
  ProviderMetadata get metadata => _updatedMetadata;

  @override
  bool canHandle(TransactionRequest request) => _service.canHandle(request);

  @override
  Future<TransactionResult> process(TransactionRequest request) =>
      _service.process(request);

  @override
  Future<bool> cancel(String transactionId) => _service.cancel(transactionId);
}
