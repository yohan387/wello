import 'package:dartz/dartz.dart';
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
  List<ProviderMetaData> get availableProviders;
  FutureResult<TransactionResult> processDeposit(DepositRequest request);
  Stream<TransactionStatus> getDepositStatus(String transactionId);
}

class DepositRepo implements IDepositRepo {
  final IWelloBackendService _backendService;
  final List<IDepositService> _providerServices = [];
  late final Future<void> _initFuture;

  DepositRepo({
    required DepositServiceFactory providerServiceFactory,
    required IWelloBackendService backendService,
  }) : _backendService = backendService {
    _initFuture = providerServiceFactory.createDepositServices().then((
      providerServices,
    ) {
      _providerServices.addAll(providerServices);
    });
  }

  Future<void> initialize() => _initFuture;

  @override
  List<ProviderMetaData> get availableProviders =>
      List.unmodifiable(_providerServices.map((e) => e.metaData));

  @override
  FutureResult<TransactionResult> processDeposit(DepositRequest request) async {
    final provider = _providerServices.firstWhere(
      (p) => p.canHandle(request),
      orElse: () => throw InternalAppException(
        message: "Aucun fournisseur compatible trouvé",
        description: "Aucun fournisseur compatible trouvé",
      ),
    );

    final result = await provider.processDeposit(request);
    return Right(result);
  }

  @override
  Stream<TransactionStatus> getDepositStatus(String transactionId) {
    return _backendService.getTransactionStatus(transactionId);
  }
}
