import 'package:welloo_sdk/src/shared/data/i_auth_token_service.dart';
import 'package:welloo_sdk/src/features/providers/datasources/i_providers_data_source.dart';
import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_type.dart';
import 'package:welloo_sdk/src/features/providers/services/_provider_service_interface.dart';

class ProviderRepository {
  final IProvidersDataSource _dataSource;
  final IAuthTokenService _tokenService;
  final List<IProviderService> _availableImplementations;

  final Map<String, IProviderService> _providers = {};

  bool _initialized = false;

  ProviderRepository({
    required IProvidersDataSource dataSource,
    required IAuthTokenService tokenService,
    required List<IProviderService> availableImplementations,
  }) : _dataSource = dataSource,
       _tokenService = tokenService,
       _availableImplementations = availableImplementations;

  bool get isInitialized => _initialized;

  /// Get valid access token from token service
  Future<String> _getAccessToken() async {
    return await _tokenService.getAccessToken();
  }

  /// Initialize registry by fetching providers from backend
  /// and matching with local implementations
  Future<void> initialize() async {
    if (_initialized) return;

    try {

      final accessToken = await _getAccessToken();

      final backendProviders = await _fetchAllProviders(accessToken);

      for (var backendMetadata in backendProviders) {
        IProviderService? implementation;
        try {
          implementation = _availableImplementations.firstWhere(
            (impl) => impl.metadata.code == backendMetadata.code,
          );
        } catch (e) {
          implementation = null;
        }

        if (implementation != null) {
          final mergedMetadata = _mergeMetadata(
            implementation.metadata,
            backendMetadata,
          );

          _providers[backendMetadata.code] = _wrapWithMetadata(
            implementation,
            mergedMetadata,
          );
        } else {
        }
      }

      _initialized = true;
    } catch (e) {
      rethrow;
    }
  }

  /// Get all providers that support a specific transaction type
  List<ProviderMetadata> getProvidersFor(TransactionType type) {
    if (!_initialized) {
      throw StateError('ProviderRepository not initialized');
    }

    final providers = _providers.values
        .where((provider) => provider.metadata.supports(type))
        .where((provider) => provider.metadata.isAvailable)
        .map((provider) => provider.metadata)
        .toList();

    providers.sort((a, b) {
      if (a.code == 'OP005') return -1;
      if (b.code == 'OP005') return 1;
      if (a.isAvailable == b.isAvailable) {
        return a.displayName.compareTo(b.displayName);
      }
      return a.isAvailable ? -1 : 1;
    });

    return providers;
  }

  /// Find provider that can handle a specific request
  IProviderService? findProviderFor(TransactionRequest request) {
    try {
      return _providers.values.firstWhere(
        (provider) => provider.canHandle(request),
      );
    } catch (e) {
      return null;
    }
  }

  /// Force refresh provider data from backend
  Future<void> refresh() async {
    _initialized = false;
    _providers.clear();
    await initialize();
  }

  Future<List<ProviderMetadata>> _fetchAllProviders(String? token) async {
    final allProviders = <ProviderMetadata>[];

    for (var type in TransactionType.values) {
      try {
        final providers = await _dataSource.getProvidersMetaData(
          token: token ?? '',
          transactionType: type,
        );
        allProviders.addAll(providers);
      } catch (e) {
      }
    }

    final uniqueProviders = <String, ProviderMetadata>{};
    for (var provider in allProviders) {
      if (uniqueProviders.containsKey(provider.code)) {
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

  @override
  Future<TransactionResult> checkTransactionStatus(String transactionId) =>
      _service.checkTransactionStatus(transactionId);

  @override
  Future<TransactionResult> checkDepositStatus(String transactionId) =>
      _service.checkDepositStatus(transactionId);
}
