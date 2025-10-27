import 'package:dartz/dartz.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:welloo_sdk/src/common/interfaces/provider_meta_data.dart';

import 'package:welloo_sdk/src/common/services/backend_service.dart';
import 'package:welloo_sdk/src/common/dto/request.dart';
import 'package:welloo_sdk/src/common/entities/transaction_result.dart';
import 'package:welloo_sdk/src/common/others/enums.dart';
import 'package:welloo_sdk/src/common/errors/error.dart';
import 'package:welloo_sdk/src/common/others/typedefs.dart';
import 'package:welloo_sdk/src/features/deposit/data/providers/_deposit_service_factory.dart';
import 'package:welloo_sdk/src/features/deposit/data/providers/interface.dart';

abstract interface class IDepositRepo {
  bool get isInitialized;
  Future<void> initialize();
  List<ProviderMetaData> get availableProviders;
  FutureResult<TransactionResult> processDeposit(DepositRequest request);
  Stream<TransactionStatus> getDepositStatus(String transactionId);
}

class DepositRepo implements IDepositRepo {
  final IWelloBackendService _backendService;
  final DepositServiceFactory _providerServiceFactory;
  final List<IDepositService> _providerServices = [];

  bool _initialized = false;

  DepositRepo({
    required DepositServiceFactory providerServiceFactory,
    required IWelloBackendService backendService,
  }) : _backendService = backendService,
       _providerServiceFactory = providerServiceFactory;

  @override
  bool get isInitialized => _initialized;

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      final services = await _providerServiceFactory.createDepositServices();
      _providerServices.addAll(services);
      _initialized = true;
    } catch (e) {
      _initialized = false;
      rethrow;
    }
  }

  @override
  List<ProviderMetaData> get availableProviders {
    if (!_initialized) {
      throw StateError('DepositRepo not initialized. Call initialize() first.');
    }
    return _providerServices
        .map((service) => service.metaData)
        .whereType<ProviderMetaData>()
        .toList();
  }

  @override
  FutureResult<TransactionResult> processDeposit(DepositRequest request) async {
    if (!_initialized) {
      return const Left(
        InternalAppFailure(description: 'Repository not initialized'),
      );
    }

    try {
      final provider = _providerServices.firstWhere(
        (p) => p.canHandle(request),
        orElse: () => throw InternalAppException(
          message: "Aucun fournisseur compatible trouvé",
          description: "Aucun fournisseur compatible trouvé",
        ),
      );

      final result = await provider.processDeposit(request);
      if (result is WaveDepositResult) {
        if (result.launchUrl.startsWith('https://pay.wave.com')) {
          launchUrl(Uri.parse(result.launchUrl));
        }
      }

      return Right(result);
    } on InternalAppException catch (e) {
      return Left(InternalAppFailure(description: e.description));
    } on Exception catch (e) {
      return Left(InternalAppFailure(description: e.toString()));
    }
  }

  @override
  Stream<TransactionStatus> getDepositStatus(String transactionId) {
    return _backendService.getTransactionStatus(transactionId);
  }
}
