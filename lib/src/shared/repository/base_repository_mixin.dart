import 'dart:developer';
import 'package:dartz/dartz.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/shared/errors/app_failures.dart';
import 'package:welloo_sdk/src/shared/network/network_info.dart';
import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';

/// Mixin pour centraliser la gestion des erreurs dans les repositories
///
/// Ce mixin fournit des méthodes utilitaires pour exécuter des actions
/// avec une gestion automatique des erreurs et conversion en Failure.
///
/// Inspiré de l'approche wello-preview-version avec amélioration.
mixin BaseRepositoryMixin {
  /// Service de vérification de connexion réseau
  INetworkInfo get networkInfo;

  /// Exécute une action avec vérification de connexion et gestion d'erreurs
  ///
  /// Cette méthode :
  /// 1. Vérifie la connexion Internet avant d'exécuter l'action
  /// 2. Exécute l'action fournie
  /// 3. Convertit automatiquement les exceptions en Failure appropriés
  /// 4. Retourne Either<Failure, T> pour forcer la gestion explicite des erreurs
  ///
  /// [action] : Action à exécuter qui peut lancer des exceptions
  ///
  /// Returns [Right(T)] en cas de succès, [Left(Failure)] en cas d'erreur
  ResultFuture<T> executeWithConnectionCheck<T>(
    Future<T> Function() action,
  ) async {
    try {
      // Vérifier la connexion Internet
      final isConnected = await networkInfo.isConnected;
      if (!isConnected) {
        log('BaseRepositoryMixin: No internet connection');
        return const Left(NetworkFailure());
      }

      // Exécuter l'action
      final result = await action();
      return Right(result);
    } on ServerException catch (e) {
      log('BaseRepositoryMixin: ServerException - $e');
      return const Left(ServerFailure());
    } on NetworkException catch (e) {
      log('BaseRepositoryMixin: NetworkException - $e');
      return const Left(NetworkFailure());
    } on CacheException catch (e) {
      log('BaseRepositoryMixin: CacheException - $e');
      return const Left(CacheFailure());
    } on AuthenticationException catch (e) {
      log('BaseRepositoryMixin: AuthenticationException - $e');
      return const Left(AuthFailure());
    } on ValidationException catch (e) {
      log('BaseRepositoryMixin: ValidationException - $e');
      return Left(ValidationFailure(e.message));
    } catch (e) {
      log('BaseRepositoryMixin: Unknown error - $e');
      return const Left(UnknownFailure());
    }
  }

  /// Exécute une action avec gestion d'erreurs seulement (sans vérification de connexion)
  ///
  /// Utile pour les opérations qui n'ont pas besoin de connexion Internet
  /// (ex: récupération depuis le cache, opérations locales)
  ///
  /// [action] : Action à exécuter qui peut lancer des exceptions
  ///
  /// Returns [Right(T)] en cas de succès, [Left(Failure)] en cas d'erreur
  ResultFuture<T> executeWithFailureHandling<T>(
    Future<T> Function() action,
  ) async {
    try {
      final result = await action();
      return Right(result);
    } on ServerException catch (e) {
      log('BaseRepositoryMixin: ServerException - $e');
      return const Left(ServerFailure());
    } on NetworkException catch (e) {
      log('BaseRepositoryMixin: NetworkException - $e');
      return const Left(NetworkFailure());
    } on CacheException catch (e) {
      log('BaseRepositoryMixin: CacheException - $e');
      return const Left(CacheFailure());
    } on AuthenticationException catch (e) {
      log('BaseRepositoryMixin: AuthenticationException - $e');
      return const Left(AuthFailure());
    } on ValidationException catch (e) {
      log('BaseRepositoryMixin: ValidationException - $e');
      return Left(ValidationFailure(e.message));
    } catch (e) {
      log('BaseRepositoryMixin: Unknown error - $e');
      return const Left(UnknownFailure());
    }
  }
}
