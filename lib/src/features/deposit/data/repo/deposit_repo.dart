import 'package:dartz/dartz.dart';

import 'package:welloo_sdk/src/common/services/backend_service.dart';
import 'package:welloo_sdk/src/common/dto/request.dart';
import 'package:welloo_sdk/src/common/entities/transaction_result.dart';
import 'package:welloo_sdk/src/common/enums/transaction_status.dart';
import 'package:welloo_sdk/src/common/errors/error.dart';
import 'package:welloo_sdk/src/common/typedefs.dart';
import 'package:welloo_sdk/src/features/deposit/data/providers/_provider_factory.dart';
import 'package:welloo_sdk/src/features/deposit/data/providers/interface.dart';

abstract interface class IDepositRepo {
  List<IDepositProvider> get availableProviders;
  FutureResult<TransactionResult> processDeposit(DepositRequest request);
  Stream<TransactionStatus> getDepositStatus(String transactionId);
}

class DepositRepo implements IDepositRepo {
  final IWelloBackendService _backendService;
  final List<IDepositProvider> _providers = [];
  late final Future<void> _initFuture;

  DepositRepo({
    required ProviderFactory providerFactory,
    required IWelloBackendService backendService,
  }) : _backendService = backendService {
    _initFuture = providerFactory.createDepositProviders().then((providers) {
      _providers.addAll(providers);
    });
  }

  Future<void> initialize() => _initFuture;

  @override
  List<IDepositProvider> get availableProviders =>
      List.unmodifiable(_providers);

  @override
  FutureResult<TransactionResult> processDeposit(DepositRequest request) async {
    final provider = _providers.firstWhere(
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
