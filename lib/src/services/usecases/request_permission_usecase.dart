import 'package:welloo_sdk/src/services/contact_repository.dart';

/// Use case for requesting contact permission
class RequestPermissionUseCase {
  final ContactRepository _repository;

  RequestPermissionUseCase(this._repository);

  /// Execute: Request permission to access contacts
  Future<bool> execute() async {
    return await _repository.requestPermission();
  }
}
