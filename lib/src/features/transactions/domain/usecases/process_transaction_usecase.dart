import 'dart:developer';
import 'package:dartz/dartz.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/shared/config/polling_config.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/shared/errors/app_failures.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';
import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';

/// Use case pour traiter une transaction générique avec polling automatique
///
/// Trouve le provider approprié, traite la transaction et vérifie le statut
/// final en polling si nécessaire
class ProcessTransactionUseCase {
  final ProviderRepository _providerRepo;
  final PollingConfig _pollingConfig;

  ProcessTransactionUseCase({
    required ProviderRepository providerRepo,
    PollingConfig? pollingConfig,
  })  : _providerRepo = providerRepo,
        _pollingConfig = pollingConfig ?? PollingConfig.defaultConfig;

  /// Execute: Traite une transaction avec polling automatique
  ///
  /// 1. Trouve le provider approprié
  /// 2. Initie la transaction
  /// 3. Si le statut est pending, lance le polling automatique
  /// 4. Retourne le résultat final (succeeded ou failed)
  ResultFuture<TransactionResult> execute(TransactionRequest request) async {
    try {
      final provider = _providerRepo.findProviderFor(request);

      if (provider == null) {
        return const Left(
          ServerFailure('Service momentanément indisponible'),
        );
      }

      // 1. Initier la transaction
      final initialResult = await provider.process(request);

      log('🔍 DEBUG ProcessTransaction - Résultat initial: ${initialResult.status}');

      // 2. Vérifier si polling nécessaire
      if (_shouldPoll(initialResult.status)) {
        log('🔍 DEBUG ProcessTransaction - Démarrage du polling pour ${initialResult.transactionId}');
        return await _pollTransactionStatus(provider, initialResult.transactionId);
      }

      // 3. Retourner directement si statut final
      return Right(initialResult);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on AuthenticationException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return const Left(
        UnknownFailure("Une erreur inattendue s'est produite"),
      );
    }
  }

  /// Vérifie si le polling est nécessaire pour ce statut
  bool _shouldPoll(TransactionStatus status) {
    return status == TransactionStatus.pending ||
           status == TransactionStatus.inProgress;
  }

  /// Polle le statut de la transaction jusqu'à obtenir un résultat final
  Future<Either<Failure, TransactionResult>> _pollTransactionStatus(
    dynamic provider,
    String transactionId,
  ) async {
    for (int attempt = 1; attempt <= _pollingConfig.maxAttempts; attempt++) {
      log('🔍 DEBUG ProcessTransaction - Tentative $attempt/${_pollingConfig.maxAttempts}');

      // Attendre avant de vérifier (sauf pour la première tentative)
      if (attempt > 1) {
        await Future.delayed(_pollingConfig.interval);
      }

      try {
        final result = await provider.checkTransactionStatus(transactionId);

        log('🔍 DEBUG ProcessTransaction - Statut reçu: ${result.status}');

        // Vérifier si on a un statut final
        if (_isFinalStatus(result.status)) {
          log('🔍 DEBUG ProcessTransaction - Statut final atteint: ${result.status}');
          return Right(result);
        }
      } catch (e) {
        log('🔍 DEBUG ProcessTransaction - Erreur lors du polling (tentative $attempt): $e');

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
