import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/common/entities/transaction_type.dart';
import 'package:welloo_sdk/src/common/services/backend_service.dart';
import 'package:welloo_sdk/src/common/services/local/local_data_source.dart';
import 'package:welloo_sdk/src/features/deposit/data/providers/interface.dart';

class DepositServiceFactory {
  final IWelloBackendService _backendService;
  final ILocaDataSource _localDataSource;
  final http.Client _httpClient;

  Future<String> get accessToken =>
      _localDataSource.getClientWalletInfos().then((wallet) => wallet.token!);

  DepositServiceFactory({
    required IWelloBackendService backendService,
    required ILocaDataSource localDataSource,
    required http.Client httpClient,
  }) : _backendService = backendService,
       _localDataSource = localDataSource,
       _httpClient = httpClient;

  // Provider constructors with HTTP client injection
  Map<String, IDepositService Function(http.Client)>
  get _providerConstructors => {
    "OP004": (client) => WaveDepositService(httpClient: client),
    // "Mtn": (client) => MtnDepositService(httpClient: client),
    // Add other providers here
  };

  Future<List<IDepositService>> createDepositServices() async {
    final token = await accessToken;
    final providersMetaData = await _backendService.getProvidersMetaData(
      token: token,
      transactionType: DepositType(),
    );
    final List<IDepositService> providers = [];

    for (var metaData in providersMetaData) {
      final constructor = _providerConstructors[metaData.name];
      if (constructor != null) {
        final provider = constructor(_httpClient);
        provider.metaData = metaData;
        providers.add(provider);
      }
      // Otherwise, unknown provider: log or ignore
    }
    return providers;
  }
}
