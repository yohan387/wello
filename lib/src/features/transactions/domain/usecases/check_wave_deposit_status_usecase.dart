import 'dart:developer';
import 'package:dartz/dartz.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/providers/services/wave_provider_service.dart';
import 'package:welloo_sdk/src/shared/config/polling_config.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/shared/errors/app_failures.dart';
import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';

/// Use case pour vérifier le statut d'un dépôt Wave avec polling automatique
///
/// Utilisé après que l'utilisateur revienne de l'application Wave
/// pour obtenir le résultat final du paiement
class CheckWaveDepositStatusUseCase {
  final WaveProviderService _waveService;
  final PollingConfig _pollingConfig;

  CheckWaveDepositStatusUseCase({
    required WaveProviderService waveService,
    PollingConfig? pollingConfig,
  })  : _waveService = waveService,
        _pollingConfig = pollingConfig ?? PollingConfig.waveConfig;

  /// Execute: Vérifie le statut du dépôt Wave avec polling automatique
  ///
  /// Polle l'API Wave jusqu'à obtenir un statut final (succeeded ou failed)
  ResultFuture<TransactionResult> execute(String transactionId) async {
    try {
      return await _pollDepositStatus(transactionId);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on AuthenticationException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return const Left(
        UnknownFailure("Erreur lors de la vérification du statut"),
      );
    }
  }

  /// Polle le statut du dépôt jusqu'à obtenir un résultat final
  Future<Either<Failure, TransactionResult>> _pollDepositStatus(
    String transactionId,
  ) async {
    log('🔍 DEBUG CheckWaveDeposit - Démarrage du polling pour $transactionId');

    for (int attempt = 1; attempt <= _pollingConfig.maxAttempts; attempt++) {
      log('🔍 DEBUG CheckWaveDeposit - Tentative $attempt/${_pollingConfig.maxAttempts}');

      // Attendre avant de vérifier (sauf pour la première tentative)
      if (attempt > 1) {
        await Future.delayed(_pollingConfig.interval);
      }

      try {
        final result = await _waveService.checkTransactionStatus(transactionId);

        log('🔍 DEBUG CheckWaveDeposit - Statut reçu: ${result.status}');

        // Vérifier si on a un statut final
        if (_isFinalStatus(result.status)) {
          log('🔍 DEBUG CheckWaveDeposit - Statut final atteint: ${result.status}');
          return Right(result);
        }
      } catch (e) {
        log('🔍 DEBUG CheckWaveDeposit - Erreur lors du polling (tentative $attempt): $e');

        // Si c'est la dernière tentative, retourner une erreur
        if (attempt == _pollingConfig.maxAttempts) {
          if (e is ServerException) {
            return Left(ServerFailure(e.message));
          } else if (e is NetworkException) {
            return Left(NetworkFailure(e.message));
          } else if (e is AuthenticationException) {
            return Left(AuthFailure(e.message));
          } else {
            return const Left(
              UnknownFailure("Erreur lors de la vérification du statut"),
            );
          }
        }
        // Sinon, on continue avec la prochaine tentative
      }
    }

    // Si on arrive ici, le polling a échoué (max tentatives atteintes sans statut final)
    return const Left(
      ServerFailure('Vérification du statut impossible'),
    );
  }

  /// Vérifie si le statut est final (succeeded, failed, canceled)
  bool _isFinalStatus(TransactionStatus status) {
    return status == TransactionStatus.succeeded ||
           status == TransactionStatus.failed ||
           status == TransactionStatus.canceled;
  }
}
