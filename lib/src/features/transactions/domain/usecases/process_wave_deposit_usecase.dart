import 'package:dartz/dartz.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/providers/services/wave_provider_service.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/shared/errors/app_failures.dart';
import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';

/// Use case pour initier un dépôt Wave
///
/// 1. Initie le dépôt et obtient l'URL de paiement
/// 2. Lance l'application Wave pour que l'utilisateur paie
/// 3. Retourne inProgress (le polling se fera avec CheckWaveDepositStatusUseCase)
class ProcessWaveDepositUseCase {
  final WaveProviderService _waveService;

  ProcessWaveDepositUseCase({
    required WaveProviderService waveService,
  }) : _waveService = waveService;

  ResultFuture<TransactionResult> execute(DepositRequest request) async {
    try {
      final initialResult = await _waveService.processDeposit(request);

      if (initialResult is! WaveDepositResult) {
        return const Left(
          ServerFailure('Erreur lors du dépôt'),
        );
      }

      if (!initialResult.launchUrl.startsWith('https://pay.wave.com')) {
        return const Left(
          ServerFailure('Impossible de procéder au paiement Wave'),
        );
      }

      final uri = Uri.parse(initialResult.launchUrl);

      try {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );

        if (!launched) {
          return const Left(
            ServerFailure('Impossible d\'ouvrir l\'application Wave'),
          );
        }
      } on Exception {
        return const Left(
          ServerFailure('Impossible d\'ouvrir l\'application Wave'),
        );
      }

      return Right(
        TransactionResult(
          status: TransactionStatus.inProgress,
          transactionId: initialResult.transactionId,
          timestamp: DateTime.now(),
        ),
      );
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on AuthenticationException catch (e) {
      return Left(AuthFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on Exception {
      return const Left(
        UnknownFailure('Une erreur inattendue s\'est produite'),
      );
    }
  }
}
