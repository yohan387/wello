import 'package:dartz/dartz.dart';
import 'package:flutter_contacts/flutter_contacts.dart' as fc;
import 'package:welloo_sdk/src/common/errors/error.dart';

typedef ResultNow<T> = Either<Failure, T>;

typedef FutureResult<T> = Future<ResultNow<T>>;

typedef ResultVoid = FutureResult<void>;

typedef DynamicMap = Map<String, dynamic>;

typedef ListOfDynamicMap = List<DynamicMap>;

typedef DynamicList = List<dynamic>;

typedef DeviceContact = fc.Contact;
