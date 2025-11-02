import 'dart:developer';
import 'package:dartz/dartz.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/providers/services/wave_provider_service.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/shared/errors/app_failures.dart';
import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';

/// Use case pour traiter un dépôt Wave avec lancement de l'app et polling
///
/// Ce use case orchestre le flux complet:
/// 1. Initie le dépôt via WaveProviderService
/// 2. Valide l'URL de lancement
/// 3. Lance l'application Wave
/// 4. Poll le statut de la transaction jusqu'à obtenir un état terminal
class ProcessWaveDepositUseCase {
  final WaveProviderService _waveService;

  ProcessWaveDepositUseCase({
    required WaveProviderService waveService,
  }) : _waveService = waveService;

  /// Traite un dépôt Wave avec lancement de l'app et polling
  ///
  /// [request] La requête de dépôt contenant le montant et les numéros de téléphone
  ///
  /// Returns [Either<Failure, TransactionResult>]:
  /// - Left: Failure si une erreur survient
  /// - Right: TransactionResult avec le statut final de la transaction
  ResultFuture<TransactionResult> execute(DepositRequest request) async {
    try {
      // 1. Initier le dépôt
      log('ProcessWaveDepositUseCase: Initiating Wave deposit for ${request.amount}');
      final initialResult = await _waveService.processDeposit(request);

      // 2. Vérifier que c'est bien un WaveDepositResult avec launchUrl
      if (initialResult is! WaveDepositResult) {
        log('ProcessWaveDepositUseCase: Invalid response type: ${initialResult.runtimeType}');
        return const Left(
          ServerFailure('Erreur lors du dépôt'),
        );
      }

      // 3. Valider l'URL de lancement
      if (!initialResult.launchUrl.startsWith('https://pay.wave.com')) {
        log('ProcessWaveDepositUseCase: Invalid launch URL: ${initialResult.launchUrl}');
        return const Left(
          ServerFailure('Impossible de procéder au paiement Wave'),
        );
      }

      // 4. Lancer l'application Wave
      log('ProcessWaveDepositUseCase: Launching Wave app: ${initialResult.launchUrl}');
      final uri = Uri.parse(initialResult.launchUrl);

      try {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );

        if (!launched) {
          log('ProcessWaveDepositUseCase: Failed to launch Wave app');
          return const Left(
            ServerFailure('Impossible d\'ouvrir l\'application Wave'),
          );
        }
      } on Exception catch (e, stackTrace) {
        log('ProcessWaveDepositUseCase: Exception launching Wave app: $e\n$stackTrace');
        return const Left(
          ServerFailure('Impossible d\'ouvrir l\'application Wave'),
        );
      }

      // 5. Attendre un court délai avant de commencer le polling
      // Cela laisse le temps à l'utilisateur de passer à l'app Wave
      await Future.delayed(const Duration(seconds: 2));

      // 6. Polling du statut de la transaction
      log('ProcessWaveDepositUseCase: Starting status polling for ${initialResult.transactionId}');
      final finalResult = await _waveService.checkDepositStatusWithPolling(
        initialResult.transactionId,
        maxRetries: 30, // 30 * 2s = 1 minute max
        retryDelay: const Duration(seconds: 2),
      );

      log('ProcessWaveDepositUseCase: Final status: ${finalResult.status}');
      return Right(finalResult);
    } on ServerException catch (e) {
      log('ProcessWaveDepositUseCase: ServerException: ${e.message} - ${e.error} (${e.context})');
      return Left(ServerFailure(e.message));
    } on AuthenticationException catch (e) {
      log('ProcessWaveDepositUseCase: AuthenticationException: ${e.message} (${e.context})');
      return Left(AuthFailure(e.message));
    } on NetworkException catch (e) {
      log('ProcessWaveDepositUseCase: NetworkException: ${e.message} - ${e.error}');
      return Left(NetworkFailure(e.message));
    } on Exception catch (e, stackTrace) {
      log('ProcessWaveDepositUseCase: Unexpected exception: $e\n$stackTrace');
      return const Left(
        UnknownFailure('Une erreur inattendue s\'est produite'),
      );
    }
  }
}
