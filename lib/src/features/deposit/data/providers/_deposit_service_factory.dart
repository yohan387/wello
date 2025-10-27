import 'package:welloo_sdk/src/common/entities/transaction_type.dart';
import 'package:welloo_sdk/src/common/services/backend_service.dart';
import 'package:welloo_sdk/src/features/deposit/data/providers/interface.dart';

class DepositServiceFactory {
  final IWelloBackendService _backendService;

  DepositServiceFactory({required IWelloBackendService backendService})
    : _backendService = backendService;

  static final Map<String, IDepositService Function()> _providerConstructors = {
    "Wave": () => WaveDepositService(),
    // "Mtn": () => MtnDepositProvider(),
    // Ajouter d'autres providers ici
  };

  Future<List<IDepositService>> createDepositServices() async {
    final providersMetaData = await _backendService.getProvidersMetaData(
      token: "",
      transactionType: DepositType(),
    );
    final List<IDepositService> providers = [];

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
