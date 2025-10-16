import 'package:uuid/uuid.dart';

String generateIdempotencyKey() {
  var uuid = const Uuid();
  return uuid.v4();
}
