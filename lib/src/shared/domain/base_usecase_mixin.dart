import 'package:dartz/dartz.dart';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/shared/errors/app_failures.dart';
import 'package:welloo_sdk/src/shared/network/network_info.dart';
import 'package:welloo_sdk/src/shared/typedefs/result_types.dart';

/// Mixin pour centraliser la gestion des erreurs dans les use cases
///
/// Ce mixin fournit des méthodes utilitaires pour exécuter des actions
/// avec une gestion automatique des erreurs et conversion en Failure.
///
/// Similaire à BaseRepositoryMixin mais pour les use cases qui wrappent
/// des services plutôt que des repositories.
mixin BaseUseCaseMixin {
  /// Service de vérification de connexion réseau
  INetworkInfo get networkInfo;

  /// Exécute une action avec gestion d'erreurs et vérification optionnelle de connexion
  ///
  /// Cette méthode :
  /// 1. Vérifie optionnellement la connexion Internet si [checkConnection] est true
  /// 2. Exécute l'action fournie
  /// 3. Convertit automatiquement les exceptions en Failure appropriés
  /// 4. Retourne `Either<Failure, T>` pour forcer la gestion explicite des erreurs
  ///
  /// [action] : Action à exécuter qui peut lancer des exceptions
  /// [checkConnection] : Si true, vérifie la connexion Internet avant l'exécution
  ///
  /// Returns [Right(T)] en cas de succès, [Left(Failure)] en cas d'erreur
  ResultFuture<T> safeExecute<T>(
    Future<T> Function() action, {
    bool checkConnection = true,
  }) async {
    try {
      if (checkConnection) {
        final isConnected = await networkInfo.isConnected;
        if (!isConnected) {
          return const Left(NetworkFailure());
        }
      }

      final result = await action();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } on AuthenticationException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return const Left(
        UnknownFailure("Une erreur inattendue s'est produite."),
      );
    }
  }
}
