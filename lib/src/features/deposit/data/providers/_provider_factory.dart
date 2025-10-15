import 'package:welloo_sdk/src/common/services/backend_service.dart';
import 'package:welloo_sdk/src/features/deposit/data/providers/interface.dart';

class ProviderFactory {
  final IWelloBackendService _backendService;

  ProviderFactory({required IWelloBackendService backendService})
    : _backendService = backendService;

  static final Map<String, IDepositProvider Function()> _providerConstructors =
      {
        "Wave": () => WaveDepositProvider(),
        // "Mtn": () => MtnDepositProvider(),
        // Ajouter d'autres providers ici
      };

  Future<List<IDepositProvider>> createDepositProviders() async {
    final providersMetaData = await _backendService.fetchDepositProviders();
    final List<IDepositProvider> providers = [];

    for (var metaData in providersMetaData) {
      final constructor = _providerConstructors[metaData.name];
      if (constructor != null) {
        final provider = constructor();
        provider.metaData = metaData;
        providers.add(provider);
      }
      // Sinon, provider inconnu : log ou ignore
    }
    return providers;
  }
}
