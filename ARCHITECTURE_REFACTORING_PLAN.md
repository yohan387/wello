# Plan de Refactoring Architecture - Welloo SDK

## Objectif
Unifier l'architecture du SDK en appliquant **Clean Architecture** de manière cohérente avec des responsabilités claires par couche.

## Principes Directeurs

### 1. Séparation des Responsabilités (SOLID)

**Presentation Layer:**
- **Controllers:** État UI uniquement → appelle UseCases
- **Widgets:** Affichage pur → écoute Controllers

**Domain Layer:**
- **Entities:** Objets métier purs (pas de JSON)
- **UseCases:** Une seule responsabilité par UseCase → orchestre Repositories
- **Repositories (interfaces):** Contrats abstraits → retourne Either<Failure, Success>

**Data Layer:**
- **Repositories (impl):** Orchestre DataSources → mapping Models→Entities
- **DataSources:** I/O pur (API, cache, DB) → retourne Models, lance Exceptions
- **Models:** Serialization JSON → mapping vers Entities

### 2. Dependency Rule (Clean Architecture)

```
Presentation → Domain ← Data
              ↑
         (abstractions)
```

Les dépendances pointent toujours vers le Domain (abstractions), jamais l'inverse.

### 3. Structure de Fichiers Standardisée

```
lib/src/features/[feature]/
├── presentation/
│   ├── controllers/[feature]_controller.dart
│   ├── screens/
│   └── widgets/
├── domain/
│   ├── entities/
│   ├── usecases/
│   └── repositories/[feature]_repository.dart (abstract)
├── data/
│   ├── repositories/[feature]_repository_impl.dart
│   ├── datasources/
│   │   ├── i_[feature]_remote_datasource.dart (abstract)
│   │   ├── [feature]_remote_datasource.dart
│   │   ├── i_[feature]_local_datasource.dart (abstract)
│   │   ├── [feature]_local_datasource.dart
│   │   └── mock_[feature]_datasource.dart
│   └── models/
└── di/[feature]_injection.dart
```

---

## Phase 1: Standardisation des Repositories (PRIORITÉ HAUTE)

### 1.1. Authentication Repository

**Problème actuel:**
- `AuthRepository` est concret (pas abstract)
- Mélange domain et data concerns
- Impossible à mocker facilement

**Actions:**

**Étape 1:** Créer l'interface abstract
```dart
// lib/src/features/authentication/domain/repositories/auth_repository.dart
abstract class AuthRepository {
  Future<Either<Failure, Client>> registerClient({
    required String accessToken,
    required String refreshToken,
  });

  Future<Either<Failure, void>> logout();

  Future<Either<Failure, bool>> isUserRegistered();

  Future<Either<Failure, Client>> getCurrentClient();

  Future<Either<Failure, Wallet>> getCurrentWallet();
}
```

**Étape 2:** Renommer implementation actuelle
```bash
# Renommer
mv lib/src/features/authentication/domain/auth_repository.dart \
   lib/src/features/authentication/data/repositories/auth_repository_impl.dart
```

**Étape 3:** Mettre à jour AuthRepositoryImpl
```dart
// lib/src/features/authentication/data/repositories/auth_repository_impl.dart
class AuthRepositoryImpl
    with BaseRepositoryMixin
    implements AuthRepository {

  final IAuthenticationDataSource _remoteDataSource;
  final IClientLocalStorageService _localStorage;
  final IAuthTokenService _tokenService;
  final INetworkInfo _networkInfo;

  AuthRepositoryImpl({
    required IAuthenticationDataSource remoteDataSource,
    required IClientLocalStorageService localStorage,
    required IAuthTokenService tokenService,
    required INetworkInfo networkInfo,
  }) : _remoteDataSource = remoteDataSource,
       _localStorage = localStorage,
       _tokenService = tokenService,
       _networkInfo = networkInfo;

  @override
  Future<Either<Failure, Client>> registerClient({
    required String accessToken,
    required String refreshToken,
  }) async {
    return executeWithConnectionCheck(
      networkInfo: _networkInfo,
      execute: () async {
        // Sauvegarder les tokens
        await _tokenService.saveTokens(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );

        // Récupérer le client
        final clientModel = await _remoteDataSource.getCurrentClient();
        final client = clientModel.toDomain();

        // Sauvegarder en local
        await _localStorage.saveClient(clientModel);

        return Right(client);
      },
    );
  }

  // ... autres méthodes
}
```

**Étape 4:** Mettre à jour DI
```dart
// lib/src/features/authentication/di/authentication_injection.dart
void init(GetIt sl) {
  // Repository (register abstract interface)
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<IAuthenticationDataSource>(),
      localStorage: sl<IClientLocalStorageService>(),
      tokenService: sl<IAuthTokenService>(),
      networkInfo: sl<INetworkInfo>(),
    ),
  );

  // DataSources
  if (SdkConfig.mockMode) {
    sl.registerLazySingleton<IAuthenticationDataSource>(
      () => AuthenticationMockDataSource(),
    );
  } else {
    sl.registerLazySingleton<IAuthenticationDataSource>(
      () => AuthenticationRemoteDataSource(
        apiClient: sl<AuthenticatedApiClient>(),
      ),
    );
  }

  // Local Storage
  sl.registerLazySingleton<IClientLocalStorageService>(
    () => ClientLocalStorageService(prefs: sl<SharedPreferences>()),
  );
}
```

### 1.2. Wallet Repository

**Actions similaires:**

1. Créer `lib/src/features/wallet/domain/repositories/wallet_repository.dart` (abstract)
2. Renommer actuel en `lib/src/features/wallet/data/repositories/wallet_repository_impl.dart`
3. Implémenter avec BaseRepositoryMixin
4. Mettre à jour DI

### 1.3. Transaction Repository (À CRÉER)

**Étape 1:** Créer l'interface
```dart
// lib/src/features/transactions/domain/repositories/transaction_repository.dart
abstract class TransactionRepository {
  Future<Either<Failure, TransactionResult>> processDeposit(DepositRequest request);

  Future<Either<Failure, TransactionResult>> processTransfer(TransferRequest request);

  Future<Either<Failure, TransactionResult>> processPayment(PaymentRequest request);

  Future<Either<Failure, TransactionResult>> checkDepositStatus(String reference);
}
```

**Étape 2:** Créer l'implémentation
```dart
// lib/src/features/transactions/data/repositories/transaction_repository_impl.dart
class TransactionRepositoryImpl
    with BaseRepositoryMixin
    implements TransactionRepository {

  final ProviderRepository _providerRepo;
  final INetworkInfo _networkInfo;

  TransactionRepositoryImpl({
    required ProviderRepository providerRepo,
    required INetworkInfo networkInfo,
  }) : _providerRepo = providerRepo,
       _networkInfo = networkInfo;

  @override
  Future<Either<Failure, TransactionResult>> processDeposit(
    DepositRequest request,
  ) async {
    return executeWithConnectionCheck(
      networkInfo: _networkInfo,
      execute: () async {
        final service = _providerRepo.getServiceByCode(request.providerCode);

        if (service == null) {
          return Left(BusinessFailure('Provider not found'));
        }

        try {
          final result = await service.processDeposit(request);
          return Right(result);
        } on AppException catch (e) {
          return Left(e.toFailure());
        }
      },
    );
  }

  // ... autres méthodes
}
```

**Étape 3:** Mettre à jour DI
```dart
// lib/src/features/transactions/di/transactions_injection.dart
void init(GetIt sl) {
  // Repository
  sl.registerLazySingleton<TransactionRepository>(
    () => TransactionRepositoryImpl(
      providerRepo: sl<ProviderRepository>(),
      networkInfo: sl<INetworkInfo>(),
    ),
  );

  // UseCases (voir Phase 2)

  // Controllers (voir Phase 3)
}
```

---

## Phase 2: Création des UseCases Manquants (PRIORITÉ HAUTE)

### Principe: Un UseCase = Une Action Métier

### 2.1. Authentication UseCases

```dart
// lib/src/features/authentication/domain/usecases/register_client_usecase.dart
class RegisterClientUseCase {
  final AuthRepository _repository;

  RegisterClientUseCase(this._repository);

  Future<Either<Failure, Client>> call({
    required String accessToken,
    required String refreshToken,
  }) async {
    // Validation des tokens
    if (accessToken.isEmpty || refreshToken.isEmpty) {
      return Left(ValidationFailure('Les tokens ne peuvent pas être vides'));
    }

    return await _repository.registerClient(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
  }
}

// lib/src/features/authentication/domain/usecases/logout_usecase.dart
class LogoutUseCase {
  final AuthRepository _repository;

  LogoutUseCase(this._repository);

  Future<Either<Failure, void>> call() async {
    return await _repository.logout();
  }
}

// lib/src/features/authentication/domain/usecases/get_current_client_usecase.dart
class GetCurrentClientUseCase {
  final AuthRepository _repository;

  GetCurrentClientUseCase(this._repository);

  Future<Either<Failure, Client>> call() async {
    return await _repository.getCurrentClient();
  }
}

// lib/src/features/authentication/domain/usecases/check_user_registered_usecase.dart
class CheckUserRegisteredUseCase {
  final AuthRepository _repository;

  CheckUserRegisteredUseCase(this._repository);

  Future<Either<Failure, bool>> call() async {
    return await _repository.isUserRegistered();
  }
}
```

### 2.2. Wallet UseCases

```dart
// lib/src/features/wallet/domain/usecases/get_wallet_balance_usecase.dart
class GetWalletBalanceUseCase {
  final WalletRepository _repository;
  final INetworkInfo _networkInfo;

  GetWalletBalanceUseCase(this._repository, this._networkInfo);

  Future<Either<Failure, Wallet>> call({bool forceRefresh = false}) async {
    if (forceRefresh) {
      if (!await _networkInfo.isConnected) {
        return Left(NetworkFailure('Pas de connexion Internet'));
      }
      return await _repository.refreshWallet();
    }

    return await _repository.getCurrentWallet();
  }
}

// lib/src/features/wallet/domain/usecases/refresh_wallet_usecase.dart
class RefreshWalletUseCase {
  final WalletRepository _repository;
  final INetworkInfo _networkInfo;

  RefreshWalletUseCase(this._repository, this._networkInfo);

  Future<Either<Failure, Wallet>> call() async {
    if (!await _networkInfo.isConnected) {
      return Left(NetworkFailure('Pas de connexion Internet'));
    }

    return await _repository.refreshWallet();
  }
}
```

### 2.3. Transaction UseCases

```dart
// lib/src/features/transactions/domain/usecases/process_deposit_usecase.dart
class ProcessDepositUseCase {
  final TransactionRepository _repository;
  final WalletRepository _walletRepo;

  ProcessDepositUseCase(this._repository, this._walletRepo);

  Future<Either<Failure, TransactionResult>> call(DepositRequest request) async {
    // Validation montant
    if (request.amount <= 0) {
      return Left(ValidationFailure('Le montant doit être positif'));
    }

    // Traiter le dépôt
    return await _repository.processDeposit(request);
  }
}

// lib/src/features/transactions/domain/usecases/process_transfer_usecase.dart
class ProcessTransferUseCase {
  final TransactionRepository _repository;
  final WalletRepository _walletRepo;

  ProcessTransferUseCase(this._repository, this._walletRepo);

  Future<Either<Failure, TransactionResult>> call(TransferRequest request) async {
    // 1. Vérifier le solde
    final walletResult = await _walletRepo.getCurrentWallet();

    return walletResult.fold(
      (failure) => Left(failure),
      (wallet) async {
        if (wallet.balance < request.amount) {
          return Left(BusinessFailure('Solde insuffisant'));
        }

        // 2. Traiter le transfert
        return await _repository.processTransfer(request);
      },
    );
  }
}

// lib/src/features/transactions/domain/usecases/process_payment_usecase.dart
class ProcessPaymentUseCase {
  final TransactionRepository _repository;

  ProcessPaymentUseCase(this._repository);

  Future<Either<Failure, TransactionResult>> call(PaymentRequest request) async {
    // Validation
    if (request.merchantId.isEmpty) {
      return Left(ValidationFailure('ID marchand requis'));
    }

    return await _repository.processPayment(request);
  }
}
```

### 2.4. Refactoriser ProcessWaveDepositUseCase

**Avant (logique mélangée):**
```dart
class ProcessWaveDepositUseCase {
  // Mélange orchestration + I/O + logique métier
}
```

**Après (séparation claire):**
```dart
// lib/src/features/transactions/domain/usecases/process_wave_deposit_usecase.dart
class ProcessWaveDepositUseCase {
  final TransactionRepository _repository;
  final IUrlLauncher _urlLauncher;

  ProcessWaveDepositUseCase(this._repository, this._urlLauncher);

  Future<Either<Failure, TransactionResult>> call(DepositRequest request) async {
    // 1. Initier le dépôt Wave
    final depositResult = await _repository.processDeposit(request);

    return depositResult.fold(
      (failure) => Left(failure),
      (result) async {
        // 2. Si URL de redirection, ouvrir Wave app
        if (result.redirectUrl != null) {
          final launched = await _urlLauncher.launch(result.redirectUrl!);

          if (!launched) {
            return Left(TechnicalFailure('Impossible d\'ouvrir l\'app Wave'));
          }

          // 3. Polling pour vérifier le statut
          return await _pollDepositStatus(result.reference);
        }

        return Right(result);
      },
    );
  }

  Future<Either<Failure, TransactionResult>> _pollDepositStatus(String reference) async {
    const maxAttempts = 30;
    const delaySeconds = 2;

    for (var i = 0; i < maxAttempts; i++) {
      await Future.delayed(Duration(seconds: delaySeconds));

      final statusResult = await _repository.checkDepositStatus(reference);

      final result = statusResult.fold(
        (failure) => null,
        (result) => result,
      );

      if (result != null && result.status != TransactionStatus.pending) {
        return Right(result);
      }
    }

    return Left(TimeoutFailure('Délai d\'attente dépassé'));
  }
}
```

### 2.5. Mettre à Jour DI pour UseCases

```dart
// lib/src/features/authentication/di/authentication_injection.dart
void init(GetIt sl) {
  // Repository
  sl.registerLazySingleton<AuthRepository>(...);

  // UseCases
  sl.registerLazySingleton(() => RegisterClientUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentClientUseCase(sl()));
  sl.registerLazySingleton(() => CheckUserRegisteredUseCase(sl()));

  // DataSources
  ...
}

// lib/src/features/wallet/di/wallet_injection.dart
void init(GetIt sl) {
  // Repository
  sl.registerLazySingleton<WalletRepository>(...);

  // UseCases
  sl.registerLazySingleton(() => GetWalletBalanceUseCase(sl(), sl()));
  sl.registerLazySingleton(() => RefreshWalletUseCase(sl(), sl()));

  // DataSources
  ...
}

// lib/src/features/transactions/di/transactions_injection.dart
void init(GetIt sl) {
  // Repository
  sl.registerLazySingleton<TransactionRepository>(...);

  // UseCases
  sl.registerLazySingleton(() => ProcessDepositUseCase(sl(), sl()));
  sl.registerLazySingleton(() => ProcessTransferUseCase(sl(), sl()));
  sl.registerLazySingleton(() => ProcessPaymentUseCase(sl()));
  sl.registerLazySingleton(() => ProcessWaveDepositUseCase(sl(), sl()));

  // Controllers (voir Phase 3)
  ...
}
```

---

## Phase 3: Création et Uniformisation des Controllers (PRIORITÉ MOYENNE)

### Principe: Controllers = State Management Uniquement

### 3.1. Pattern de Base pour tous les Controllers

```dart
// Exemple générique
abstract class BaseController<TState> extends ChangeNotifier {
  TState _state;
  TState get state => _state;

  BaseController(this._state);

  @protected
  void setState(TState newState) {
    _state = newState;
    notifyListeners();
  }
}
```

### 3.2. Auth Controller (À CRÉER)

```dart
// lib/src/features/authentication/presentation/controllers/auth_controller.dart
class AuthController extends ChangeNotifier {
  final RegisterClientUseCase _registerClient;
  final LogoutUseCase _logout;
  final GetCurrentClientUseCase _getCurrentClient;
  final CheckUserRegisteredUseCase _checkRegistered;

  AuthController({
    required RegisterClientUseCase registerClient,
    required LogoutUseCase logout,
    required GetCurrentClientUseCase getCurrentClient,
    required CheckUserRegisteredUseCase checkRegistered,
  }) : _registerClient = registerClient,
       _logout = logout,
       _getCurrentClient = getCurrentClient,
       _checkRegistered = checkRegistered;

  AuthState _state = AuthInitial();
  AuthState get state => _state;

  Future<void> register({
    required String accessToken,
    required String refreshToken,
  }) async {
    _state = AuthLoading();
    notifyListeners();

    final result = await _registerClient(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    result.fold(
      (failure) {
        _state = AuthError(failure.userMessage);
      },
      (client) {
        _state = AuthRegistered(client);
      },
    );
    notifyListeners();
  }

  Future<void> logout() async {
    final result = await _logout();

    result.fold(
      (failure) => _state = AuthError(failure.userMessage),
      (_) => _state = AuthLoggedOut(),
    );
    notifyListeners();
  }

  Future<void> checkRegistration() async {
    final result = await _checkRegistered();

    result.fold(
      (failure) => _state = AuthError(failure.userMessage),
      (isRegistered) {
        if (isRegistered) {
          _loadCurrentClient();
        } else {
          _state = AuthNotRegistered();
        }
      },
    );
    notifyListeners();
  }

  Future<void> _loadCurrentClient() async {
    final result = await _getCurrentClient();

    result.fold(
      (failure) => _state = AuthError(failure.userMessage),
      (client) => _state = AuthRegistered(client),
    );
    notifyListeners();
  }
}

// States
abstract class AuthState {}
class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthNotRegistered extends AuthState {}
class AuthRegistered extends AuthState {
  final Client client;
  AuthRegistered(this.client);
}
class AuthLoggedOut extends AuthState {}
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}
```

### 3.3. Wallet Controller (À CRÉER)

```dart
// lib/src/features/wallet/presentation/controllers/wallet_controller.dart
class WalletController extends ChangeNotifier {
  final GetWalletBalanceUseCase _getBalance;
  final RefreshWalletUseCase _refreshWallet;

  WalletController({
    required GetWalletBalanceUseCase getBalance,
    required RefreshWalletUseCase refreshWallet,
  }) : _getBalance = getBalance,
       _refreshWallet = refreshWallet;

  WalletState _state = WalletInitial();
  WalletState get state => _state;

  Future<void> loadBalance({bool forceRefresh = false}) async {
    _state = WalletLoading();
    notifyListeners();

    final result = await _getBalance(forceRefresh: forceRefresh);

    result.fold(
      (failure) => _state = WalletError(failure.userMessage),
      (wallet) => _state = WalletLoaded(wallet),
    );
    notifyListeners();
  }

  Future<void> refresh() async {
    final result = await _refreshWallet();

    result.fold(
      (failure) => _state = WalletError(failure.userMessage),
      (wallet) => _state = WalletLoaded(wallet),
    );
    notifyListeners();
  }
}

// States
abstract class WalletState {}
class WalletInitial extends WalletState {}
class WalletLoading extends WalletState {}
class WalletLoaded extends WalletState {
  final Wallet wallet;
  WalletLoaded(this.wallet);
}
class WalletError extends WalletState {
  final String message;
  WalletError(this.message);
}
```

### 3.4. Refactoriser Transaction Controllers

**TransactionController (simplifié):**
```dart
// lib/src/features/transactions/presentation/controllers/transaction_controller.dart
class TransactionController extends ChangeNotifier {
  final ProcessDepositUseCase? _processDeposit;
  final ProcessTransferUseCase? _processTransfer;
  final ProcessPaymentUseCase? _processPayment;
  final ProviderRepository _providerRepo;

  TransactionController({
    ProcessDepositUseCase? processDeposit,
    ProcessTransferUseCase? processTransfer,
    ProcessPaymentUseCase? processPayment,
    required ProviderRepository providerRepo,
  }) : _processDeposit = processDeposit,
       _processTransfer = processTransfer,
       _processPayment = processPayment,
       _providerRepo = providerRepo;

  TransactionState _state = TransactionInitial();
  TransactionState get state => _state;

  // Flow data (collecté via l'UI)
  String? _providerCode;
  double? _amount;
  String? _phoneNumber;

  // Providers
  List<ProviderMetadata> _providers = [];
  List<ProviderMetadata> get providers => _providers;

  Future<void> loadProviders() async {
    final providers = await _providerRepo.getAvailableProviders();
    _providers = providers;
    notifyListeners();
  }

  void selectProvider(String code) {
    _providerCode = code;
    notifyListeners();
  }

  void setAmount(double amount) {
    _amount = amount;
    notifyListeners();
  }

  void setPhoneNumber(String phone) {
    _phoneNumber = phone;
    notifyListeners();
  }

  Future<void> processDeposit(DepositRequest request) async {
    if (_processDeposit == null) {
      throw Exception('ProcessDepositUseCase not provided');
    }

    _state = TransactionProcessing();
    notifyListeners();

    final result = await _processDeposit!(request);

    result.fold(
      (failure) => _state = TransactionError(failure.userMessage),
      (transactionResult) => _state = TransactionSuccess(transactionResult),
    );
    notifyListeners();
  }

  // Similaire pour processTransfer, processPayment
}

// States
abstract class TransactionState {}
class TransactionInitial extends TransactionState {}
class TransactionProcessing extends TransactionState {}
class TransactionSuccess extends TransactionState {
  final TransactionResult result;
  TransactionSuccess(this.result);
}
class TransactionError extends TransactionState {
  final String message;
  TransactionError(this.message);
}
```

**DepositController (utilise Wave UseCase):**
```dart
// lib/src/features/transactions/presentation/controllers/deposit_controller.dart
class DepositController extends TransactionController {
  final ProcessWaveDepositUseCase _processWaveDeposit;

  DepositController({
    required ProcessWaveDepositUseCase processWaveDeposit,
    required ProviderRepository providerRepo,
    required ProcessDepositUseCase processDeposit,
  }) : _processWaveDeposit = processWaveDeposit,
       super(
         processDeposit: processDeposit,
         providerRepo: providerRepo,
       );

  @override
  Future<void> processDeposit(DepositRequest request) async {
    // Utiliser Wave UseCase pour Wave, sinon standard
    if (request.providerCode == ProvidersCode.wave) {
      _state = TransactionProcessing();
      notifyListeners();

      final result = await _processWaveDeposit(request);

      result.fold(
        (failure) => _state = TransactionError(failure.userMessage),
        (transactionResult) => _state = TransactionSuccess(transactionResult),
      );
      notifyListeners();
    } else {
      // Déléguer au parent
      await super.processDeposit(request);
    }
  }
}
```

### 3.5. Mettre à Jour DI pour Controllers

```dart
// lib/src/features/authentication/di/authentication_injection.dart
void init(GetIt sl) {
  // ... Repository, UseCases

  // Controller (factory pour créer nouvelle instance à chaque fois)
  sl.registerFactory(
    () => AuthController(
      registerClient: sl(),
      logout: sl(),
      getCurrentClient: sl(),
      checkRegistered: sl(),
    ),
  );
}

// lib/src/features/wallet/di/wallet_injection.dart
void init(GetIt sl) {
  // ... Repository, UseCases

  // Controller
  sl.registerFactory(
    () => WalletController(
      getBalance: sl(),
      refreshWallet: sl(),
    ),
  );
}

// lib/src/features/transactions/di/transactions_injection.dart
void init(GetIt sl) {
  // ... Repository, UseCases

  // Controllers
  sl.registerFactory(
    () => TransactionController(
      processDeposit: sl(),
      processTransfer: sl(),
      processPayment: sl(),
      providerRepo: sl(),
    ),
  );

  sl.registerFactory(
    () => DepositController(
      processWaveDeposit: sl(),
      processDeposit: sl(),
      providerRepo: sl(),
    ),
  );

  // MultiTransferController (à refactoriser si nécessaire)
  sl.registerFactory(
    () => MultiTransferController(
      processTransfer: sl(),
      providerRepo: sl(),
    ),
  );
}
```

---

## Phase 4: Standardisation des DataSources (PRIORITÉ MOYENNE)

### 4.1. Ajouter Interfaces pour Contacts

**Avant:**
```
ContactLocalDataSource (concrete)
ContactRemoteDataSource (concrete)
```

**Après:**
```dart
// lib/src/features/contacts/data/datasources/i_contact_local_datasource.dart
abstract class IContactLocalDataSource {
  Future<List<ContactModel>> getDeviceContacts();
  Future<List<ContactModel>> getCachedContacts();
  Future<void> cacheContacts(List<ContactModel> contacts);
  Future<void> clearCache();
}

// lib/src/features/contacts/data/datasources/i_contact_remote_datasource.dart
abstract class IContactRemoteDataSource {
  Future<List<String>> checkWelloUsers(List<String> phoneNumbers);
}

// Implementations existantes implémentent les interfaces
class ContactLocalDataSource implements IContactLocalDataSource { ... }
class ContactRemoteDataSource implements IContactRemoteDataSource { ... }

// Ajouter Mock
// lib/src/features/contacts/data/datasources/mock_contact_datasource.dart
class MockContactLocalDataSource implements IContactLocalDataSource {
  @override
  Future<List<ContactModel>> getDeviceContacts() async {
    await Future.delayed(Duration(seconds: 1));
    return [
      ContactModel(
        phoneNumber: '+2250123456789',
        firstName: 'John',
        lastName: 'Doe',
        isWelloUser: true,
      ),
      // ... plus de contacts mock
    ];
  }

  // ... autres méthodes
}

class MockContactRemoteDataSource implements IContactRemoteDataSource {
  @override
  Future<List<String>> checkWelloUsers(List<String> phoneNumbers) async {
    await Future.delayed(Duration(seconds: 2));
    // Simuler que 50% sont des utilisateurs Wello
    return phoneNumbers.where((p) => p.hashCode % 2 == 0).toList();
  }
}
```

### 4.2. Mettre à Jour ContactRepositoryImpl

```dart
class ContactRepositoryImpl implements ContactRepository {
  final IContactLocalDataSource _localDataSource;  // Interface
  final IContactRemoteDataSource _remoteDataSource; // Interface

  ContactRepositoryImpl({
    required IContactLocalDataSource localDataSource,
    required IContactRemoteDataSource remoteDataSource,
  }) : _localDataSource = localDataSource,
       _remoteDataSource = remoteDataSource;

  // ... implémentation
}
```

### 4.3. Mettre à Jour DI

```dart
// lib/src/features/contacts/di/contacts_injection.dart
void init(GetIt sl) {
  // DataSources
  if (SdkConfig.mockMode) {
    sl.registerLazySingleton<IContactLocalDataSource>(
      () => MockContactLocalDataSource(),
    );
    sl.registerLazySingleton<IContactRemoteDataSource>(
      () => MockContactRemoteDataSource(),
    );
  } else {
    sl.registerLazySingleton<IContactLocalDataSource>(
      () => ContactLocalDataSource(
        flutterContacts: FlutterContacts(),
        prefs: sl<SharedPreferences>(),
      ),
    );
    sl.registerLazySingleton<IContactRemoteDataSource>(
      () => ContactRemoteDataSource(
        apiClient: sl<AuthenticatedApiClient>(),
      ),
    );
  }

  // Repository
  sl.registerLazySingleton<ContactRepository>(
    () => ContactRepositoryImpl(
      localDataSource: sl<IContactLocalDataSource>(),
      remoteDataSource: sl<IContactRemoteDataSource>(),
    ),
  );

  // UseCases
  sl.registerLazySingleton(() => GetContactsUseCase(sl()));
  sl.registerLazySingleton(() => SearchContactsUseCase());

  // Controller
  sl.registerFactory(
    () => ContactController(
      getContacts: sl(),
      searchContacts: sl(),
    ),
  );
}
```

---

## Phase 5: Restructuration des Dossiers (PRIORITÉ BASSE)

### 5.1. Migrer vers structure standardisée

**Avant:**
```
lib/src/features/authentication/
├── data/
├── domain/
├── views/ (ou controllers/)
└── di/
```

**Après:**
```
lib/src/features/authentication/
├── presentation/
│   ├── controllers/
│   ├── screens/
│   └── widgets/
├── domain/
│   ├── entities/
│   ├── usecases/
│   └── repositories/
├── data/
│   ├── repositories/
│   ├── datasources/
│   └── models/
└── di/
```

### 5.2. Script de migration

```bash
#!/bin/bash

# Pour chaque feature
for feature in authentication contacts providers transactions wallet; do
  FEATURE_PATH="lib/src/features/$feature"

  # Créer nouveaux dossiers
  mkdir -p "$FEATURE_PATH/presentation/controllers"
  mkdir -p "$FEATURE_PATH/presentation/screens"
  mkdir -p "$FEATURE_PATH/presentation/widgets"
  mkdir -p "$FEATURE_PATH/domain/entities"
  mkdir -p "$FEATURE_PATH/domain/usecases"
  mkdir -p "$FEATURE_PATH/domain/repositories"
  mkdir -p "$FEATURE_PATH/data/repositories"
  mkdir -p "$FEATURE_PATH/data/datasources"
  mkdir -p "$FEATURE_PATH/data/models"

  # Déplacer fichiers existants
  # Controllers
  if [ -d "$FEATURE_PATH/controllers" ]; then
    mv "$FEATURE_PATH/controllers"/* "$FEATURE_PATH/presentation/controllers/"
  fi

  # Views/Screens/Widgets
  if [ -d "$FEATURE_PATH/views" ]; then
    # Identifier et déplacer selon le type
    find "$FEATURE_PATH/views" -name "*_controller.dart" -exec mv {} "$FEATURE_PATH/presentation/controllers/" \;
    find "$FEATURE_PATH/views" -name "*_screen.dart" -exec mv {} "$FEATURE_PATH/presentation/screens/" \;
    find "$FEATURE_PATH/views" -name "*_widget.dart" -exec mv {} "$FEATURE_PATH/presentation/widgets/" \;
    # Reste va dans widgets
    mv "$FEATURE_PATH/views"/* "$FEATURE_PATH/presentation/widgets/" 2>/dev/null
  fi

  # Domain
  if [ -d "$FEATURE_PATH/domain/repo" ]; then
    mv "$FEATURE_PATH/domain/repo"/* "$FEATURE_PATH/domain/repositories/"
  fi

  # Data
  if [ -d "$FEATURE_PATH/data/repo" ]; then
    mv "$FEATURE_PATH/data/repo"/* "$FEATURE_PATH/data/repositories/"
  fi
done

echo "Migration terminée. Vérifiez les imports dans les fichiers."
```

### 5.3. Mettre à jour les imports

Utiliser un outil comme `dart fix` ou rechercher/remplacer:

```bash
# Exemple
find lib -name "*.dart" -exec sed -i 's|features/authentication/domain/auth_repository|features/authentication/domain/repositories/auth_repository|g' {} \;
```

---

## Phase 6: Documentation et Tests (PRIORITÉ BASSE)

### 6.1. Documenter chaque couche

Créer des README dans chaque feature:

```markdown
# Authentication Feature

## Structure

### Presentation
- `AuthController`: Gère l'état d'authentification de l'UI
- Screens: Écrans de login/register (si applicable)

### Domain
- Entities: `Client`, `User`
- UseCases:
  - `RegisterClientUseCase`: Enregistre un client avec tokens
  - `LogoutUseCase`: Déconnecte l'utilisateur
  - `GetCurrentClientUseCase`: Récupère le client actuel
  - `CheckUserRegisteredUseCase`: Vérifie si utilisateur enregistré
- Repository: `AuthRepository` (abstract interface)

### Data
- Repository: `AuthRepositoryImpl` (implementation)
- DataSources:
  - `AuthenticationRemoteDataSource`: Appels API
  - `AuthenticationMockDataSource`: Mock pour tests
- Models: `ClientModel` avec JSON serialization

## Flux de données

```
UI → AuthController → UseCase → AuthRepository → DataSource → API
```

## Usage

```dart
final controller = sl<AuthController>();
await controller.register(
  accessToken: 'xxx',
  refreshToken: 'yyy',
);
```
```

### 6.2. Tests unitaires

Créer tests pour chaque couche:

```dart
// test/features/authentication/domain/usecases/register_client_usecase_test.dart
void main() {
  late RegisterClientUseCase useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = RegisterClientUseCase(mockRepository);
  });

  test('should register client successfully', () async {
    // Arrange
    final client = Client(id: '1', name: 'Test');
    when(() => mockRepository.registerClient(
      accessToken: any(named: 'accessToken'),
      refreshToken: any(named: 'refreshToken'),
    )).thenAnswer((_) async => Right(client));

    // Act
    final result = await useCase(
      accessToken: 'access',
      refreshToken: 'refresh',
    );

    // Assert
    expect(result, Right(client));
    verify(() => mockRepository.registerClient(
      accessToken: 'access',
      refreshToken: 'refresh',
    )).called(1);
  });

  test('should return ValidationFailure when tokens are empty', () async {
    // Act
    final result = await useCase(
      accessToken: '',
      refreshToken: 'refresh',
    );

    // Assert
    expect(result.isLeft(), true);
    result.fold(
      (failure) => expect(failure, isA<ValidationFailure>()),
      (_) => fail('Should return failure'),
    );
  });
}
```

---

## Checklist de Migration

### Feature: Authentication
- [ ] Phase 1: Créer AuthRepository abstract
- [ ] Phase 1: Renommer en AuthRepositoryImpl
- [ ] Phase 1: Mettre à jour DI
- [ ] Phase 2: Créer 4 UseCases
- [ ] Phase 2: Enregistrer UseCases dans DI
- [ ] Phase 3: Créer AuthController
- [ ] Phase 3: Enregistrer Controller dans DI
- [ ] Phase 4: N/A (datasources déjà interfacées)
- [ ] Phase 5: Restructurer dossiers
- [ ] Phase 6: Documentation + Tests

### Feature: Wallet
- [ ] Phase 1: Créer WalletRepository abstract
- [ ] Phase 1: Renommer en WalletRepositoryImpl
- [ ] Phase 1: Mettre à jour DI
- [ ] Phase 2: Créer 2 UseCases
- [ ] Phase 2: Enregistrer UseCases dans DI
- [ ] Phase 3: Créer WalletController
- [ ] Phase 3: Enregistrer Controller dans DI
- [ ] Phase 4: N/A (datasources déjà interfacées)
- [ ] Phase 5: Restructurer dossiers
- [ ] Phase 6: Documentation + Tests

### Feature: Transactions
- [ ] Phase 1: Créer TransactionRepository abstract
- [ ] Phase 1: Créer TransactionRepositoryImpl
- [ ] Phase 1: Mettre à jour DI
- [ ] Phase 2: Créer 3 UseCases (Deposit, Transfer, Payment)
- [ ] Phase 2: Refactoriser ProcessWaveDepositUseCase
- [ ] Phase 2: Enregistrer UseCases dans DI
- [ ] Phase 3: Refactoriser TransactionController
- [ ] Phase 3: Refactoriser DepositController
- [ ] Phase 3: Refactoriser MultiTransferController
- [ ] Phase 3: Mettre à jour DI
- [ ] Phase 4: Créer TransactionDataSources (si nécessaire)
- [ ] Phase 5: Restructurer dossiers
- [ ] Phase 6: Documentation + Tests

### Feature: Contacts
- [ ] Phase 1: N/A (déjà OK)
- [ ] Phase 2: N/A (UseCases existent)
- [ ] Phase 3: Vérifier ContactController
- [ ] Phase 4: Ajouter interfaces pour datasources
- [ ] Phase 4: Créer Mock datasources
- [ ] Phase 4: Mettre à jour DI
- [ ] Phase 5: Restructurer dossiers
- [ ] Phase 6: Documentation + Tests

### Feature: Providers
- [ ] Phase 1: Évaluer si besoin d'un repository dédié
- [ ] Phase 2: Évaluer si besoin de UseCases
- [ ] Phase 3: N/A (architecture services OK)
- [ ] Phase 4: N/A (datasources déjà interfacées)
- [ ] Phase 5: Restructurer dossiers
- [ ] Phase 6: Documentation + Tests

---

## Ordre d'Exécution Recommandé

1. **Semaine 1:** Phase 1 (Repositories) pour Authentication + Wallet
2. **Semaine 2:** Phase 1 (Repository) pour Transactions
3. **Semaine 3:** Phase 2 (UseCases) pour Authentication + Wallet
4. **Semaine 4:** Phase 2 (UseCases) pour Transactions
5. **Semaine 5:** Phase 3 (Controllers) pour toutes les features
6. **Semaine 6:** Phase 4 (DataSources) pour Contacts
7. **Semaine 7:** Phase 5 (Restructuration dossiers)
8. **Semaine 8:** Phase 6 (Documentation + Tests)

---

## Principes à Respecter

### DRY (Don't Repeat Yourself)
- Utiliser `BaseRepositoryMixin` pour tous les repositories
- Créer des base classes pour états similaires
- Partager code commun dans `/shared`

### SOLID

**S - Single Responsibility:**
- Un UseCase = une action métier
- Un Controller = gestion d'état pour un domaine
- Un DataSource = une source de données

**O - Open/Closed:**
- Repositories extensibles via nouvelles implémentations
- Controllers extensibles (ex: DepositController extends TransactionController)

**L - Liskov Substitution:**
- Toute implémentation de Repository peut remplacer l'interface
- Mock datasources peuvent remplacer real datasources

**I - Interface Segregation:**
- Repositories avec méthodes minimales
- DataSources séparés (Local vs Remote)

**D - Dependency Inversion:**
- Dépendances sur abstractions (interfaces)
- DI avec GetIt pour inverser contrôle

### Clean Architecture
- Dépendances pointent vers Domain
- Domain ne dépend de personne
- Data et Presentation dépendent de Domain

---

## Résultat Final

Après migration, chaque feature aura:

```
lib/src/features/[feature]/
├── presentation/
│   ├── controllers/           # State management
│   ├── screens/              # Full pages
│   └── widgets/              # Reusable UI
├── domain/
│   ├── entities/             # Pure business objects
│   ├── usecases/             # Business logic (1 action = 1 usecase)
│   └── repositories/         # Abstract contracts
├── data/
│   ├── repositories/         # Repository implementations
│   ├── datasources/          # I/O operations (API, cache, DB)
│   └── models/               # JSON serialization
└── di/
    └── [feature]_injection.dart  # Dependency injection
```

**Flux de données uniformisé:**
```
UI → Controller → UseCase → Repository (abstract) → Repository (impl) → DataSource → Data
     ↓ notify    ↓ Either    ↓ Either               ↓ Either          ↓ Model/Exception
```

**Bénéfices:**
- ✅ Architecture cohérente sur toutes les features
- ✅ Responsabilités claires à chaque couche
- ✅ Facile à tester (mocking via interfaces)
- ✅ Facile à maintenir (séparation concerns)
- ✅ Facile à étendre (new feature = copy structure)
- ✅ Respect SOLID + Clean Architecture
