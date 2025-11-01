import 'package:dartz/dartz.dart';
import 'package:welloo_sdk/src/shared/errors/error.dart';

typedef ResultFuture<T> = Future<Either<Failure, T>>;

typedef ResultNow<T> = Either<Failure, T>;

typedef ResultVoid = ResultFuture<void>;
