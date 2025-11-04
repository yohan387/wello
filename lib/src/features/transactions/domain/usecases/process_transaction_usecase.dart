import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/shared/network/network_info.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';
import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';
import 'package:welloo_sdk/src/shared/domain/base_usecase_mixin.dart';

/// Use case pour traiter une transaction générique
///
/// Trouve le provider approprié et traite la transaction
class ProcessTransactionUseCase with BaseUseCaseMixin {
  final ProviderRepository _providerRepo;

  @override
  final INetworkInfo networkInfo;

  ProcessTransactionUseCase({
    required ProviderRepository providerRepo,
    required this.networkInfo,
  }) : _providerRepo = providerRepo;

  /// Execute: Traite une transaction
  ///
  /// Trouve le provider approprié et délègue le traitement
  ResultFuture<TransactionResult> execute(TransactionRequest request) {
    return safeExecute(() async {
      final provider = _providerRepo.findProviderFor(request);

      if (provider == null) {
        throw ServerException(
          message: 'Service momentanément indisponible',
          error: 'Aucun provider disponible pour cette transaction',
          context: 'ProcessTransactionUseCase.execute',
        );
      }

      final result = await provider.process(request);
      return result;
    });
  }
}
