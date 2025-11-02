import 'package:dartz/dartz.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/providers/services/wave_provider_service.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/shared/errors/app_failures.dart';
import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';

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

      await Future.delayed(const Duration(seconds: 2));

      final finalResult = await _waveService.checkDepositStatusWithPolling(
        initialResult.transactionId,
        maxRetries: 30,
        retryDelay: const Duration(seconds: 2),
      );

      return Right(finalResult);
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
