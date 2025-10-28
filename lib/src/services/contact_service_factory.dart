import 'package:welloo_sdk/src/controllers/contact_controller.dart';
import 'package:welloo_sdk/src/infrastructure/contact_local_datasource.dart';
import 'package:welloo_sdk/src/infrastructure/contact_remote_datasource.dart';
import 'package:welloo_sdk/src/services/contact_repository.dart';
import 'package:welloo_sdk/src/services/contact_repository_impl.dart';

/// Factory for creating contact-related services
class ContactServiceFactory {
  static ContactController? _controller;

  /// Get or create ContactController singleton
  static ContactController getController() {
    _controller ??= _createController();
    return _controller!;
  }

  /// Reset the singleton (useful for testing)
  static void reset() {
    _controller?.dispose();
    _controller = null;
  }

  /// Create a new ContactController with all dependencies
  static ContactController _createController() {
    final localDataSource = ContactLocalDataSource();
    final remoteDataSource = ContactRemoteDataSource();

    final repository = ContactRepositoryImpl(
      localDataSource: localDataSource,
      remoteDataSource: remoteDataSource,
    );

    return ContactController(repository: repository);
  }

  /// Create a new ContactRepository
  static ContactRepository createRepository() {
    final localDataSource = ContactLocalDataSource();
    final remoteDataSource = ContactRemoteDataSource();

    return ContactRepositoryImpl(
      localDataSource: localDataSource,
      remoteDataSource: remoteDataSource,
    );
  }
}
