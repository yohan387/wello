import 'package:welloo_sdk/src/features/contacts/views/contact_controller.dart';
import 'package:welloo_sdk/src/features/contacts/data/datasources/contact_local_datasource.dart';
import 'package:welloo_sdk/src/features/contacts/data/datasources/contact_remote_datasource.dart';
import 'package:welloo_sdk/src/features/contacts/domain/usecases/search_contacts_usecase.dart';
import 'package:welloo_sdk/src/features/contacts/data/repo/contact_repository_impl.dart';

/// Factory for creating contact-related services
class ContactServiceFactory {
  static ContactController? _controller;

  /// Get or create ContactController singleton
  static ContactController getController() {
    _controller ??= _createController();
    return _controller!;
  }

  /// Create a new ContactController with all dependencies
  static ContactController _createController() {
    final localDataSource = ContactLocalDataSource();
    final remoteDataSource = ContactRemoteDataSource();

    final repository = ContactRepositoryImpl(
      localDataSource: localDataSource,
      remoteDataSource: remoteDataSource,
    );

    return ContactController(
      repository: repository,
      searchContactsUseCase: SearchContactsUseCase(),
    );
  }
}
