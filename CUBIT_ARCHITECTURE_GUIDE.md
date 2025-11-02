# Architecture Unifiée avec Cubit - Guide Complet

## Pourquoi Cubit > Bloc

### Cubit vs Bloc

| Critère | Cubit ✅ | Bloc |
|---------|----------|------|
| **Simplicité** | Méthodes directes | Events + handlers |
| **Boilerplate** | Minimal | Plus élevé |
| **Lisibilité** | Excellente | Bonne |
| **Performance** | Identique | Identique |
| **Debugging** | Time-travel | Time-travel |
| **Tests** | Super simple | Simple |
| **Learning curve** | ✅ Facile | Moyen |

### Exemple Comparatif

**Bloc (plus verbeux) :**
```dart
// 3 fichiers : events, states, bloc
abstract class WalletEvent {}
class LoadWallet extends WalletEvent {}

class WalletBloc extends Bloc<WalletEvent, WalletState> {
  WalletBloc() : super(WalletInitial()) {
    on<LoadWallet>(_onLoadWallet);
  }

  Future<void> _onLoadWallet(LoadWallet event, Emitter<WalletState> emit) async {
    // ...
  }
}

// UI
context.read<WalletBloc>().add(LoadWallet());
```

**Cubit (simple et direct) :**
```dart
// 2 fichiers : states, cubit
class WalletCubit extends Cubit<WalletState> {
  WalletCubit() : super(WalletInitial());

  Future<void> loadWallet() async {
    emit(WalletLoading());
    // ...
  }
}

// UI
context.read<WalletCubit>().loadWallet();
```

**🎯 Cubit = Bloc sans Events = Moins de code, même puissance !**

---

## 🏗️ Architecture Complète avec Cubit

### Structure de Fichiers Standardisée

```
lib/src/features/[feature]/
├── presentation/
│   ├── cubit/
│   │   ├── [feature]_cubit.dart       # Logique state management
│   │   └── [feature]_state.dart       # États
│   ├── screens/
│   │   └── [feature]_screen.dart      # Pages complètes
│   └── widgets/
│       └── [feature]_widget.dart      # Composants réutilisables
├── domain/
│   ├── entities/
│   │   └── [entity].dart              # Objets métier purs
│   ├── usecases/
│   │   └── [action]_usecase.dart      # Logique métier
│   └── repositories/
│       └── [feature]_repository.dart   # Interface abstraite
├── data/
│   ├── repositories/
│   │   └── [feature]_repository_impl.dart
│   ├── datasources/
│   │   ├── i_[feature]_remote_datasource.dart
│   │   ├── [feature]_remote_datasource.dart
│   │   ├── i_[feature]_local_datasource.dart
│   │   ├── [feature]_local_datasource.dart
│   │   └── mock_[feature]_datasource.dart
│   └── models/
│       └── [entity]_model.dart
└── di/
    └── [feature]_injection.dart
```

### Flux de Données

```
┌─────────────────────────────────────────────────────────┐
│                    PRESENTATION                          │
│  Widget → Cubit.method() → UseCase → Repository         │
│  Widget ← Cubit.emit()   ← Either   ← Data              │
└─────────────────────────────────────────────────────────┘
```

---

## 📋 Pattern Standardisé pour Tous les Cubits

### Template de Base

```dart
// lib/src/features/[feature]/presentation/cubit/[feature]_cubit.dart
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

// 1. STATES (dans fichier séparé)
part '[feature]_state.dart';

// 2. CUBIT
class [Feature]Cubit extends Cubit<[Feature]State> {
  // Dependencies (UseCases)
  final GetSomethingUseCase _getSomething;
  final UpdateSomethingUseCase _updateSomething;

  [Feature]Cubit({
    required GetSomethingUseCase getSomething,
    required UpdateSomethingUseCase updateSomething,
  })  : _getSomething = getSomething,
        _updateSomething = updateSomething,
        super([Feature]Initial());

  // Methods (appellées directement depuis l'UI)
  Future<void> loadData({bool forceRefresh = false}) async {
    emit([Feature]Loading());

    final result = await _getSomething(forceRefresh: forceRefresh);

    result.fold(
      (failure) => emit([Feature]Error(failure.userMessage)),
      (data) => emit([Feature]Loaded(data)),
    );
  }

  Future<void> updateData(UpdateParams params) async {
    // Garder l'état actuel pendant l'update
    final currentState = state;

    emit([Feature]Updating());

    final result = await _updateSomething(params);

    result.fold(
      (failure) {
        // Retourner à l'ancien état si erreur
        if (currentState is [Feature]Loaded) {
          emit(currentState);
        }
        emit([Feature]Error(failure.userMessage));
      },
      (data) => emit([Feature]Loaded(data)),
    );
  }

  void reset() {
    emit([Feature]Initial());
  }
}
```

### Template des States

```dart
// lib/src/features/[feature]/presentation/cubit/[feature]_state.dart
part of '[feature]_cubit.dart';

abstract class [Feature]State extends Equatable {
  const [Feature]State();

  @override
  List<Object?> get props => [];
}

class [Feature]Initial extends [Feature]State {}

class [Feature]Loading extends [Feature]State {}

class [Feature]Updating extends [Feature]State {}

class [Feature]Loaded extends [Feature]State {
  final DataType data;

  const [Feature]Loaded(this.data);

  @override
  List<Object?> get props => [data];
}

class [Feature]Error extends [Feature]State {
  final String message;

  const [Feature]Error(this.message);

  @override
  List<Object?> get props => [message];
}
```

---

## 🎯 Exemples Concrets par Feature

### 1. Wallet Cubit

```dart
// lib/src/features/wallet/presentation/cubit/wallet_cubit.dart
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/features/wallet/domain/entities/wallet.dart';
import 'package:welloo_sdk/src/features/wallet/domain/usecases/get_wallet_balance_usecase.dart';
import 'package:welloo_sdk/src/features/wallet/domain/usecases/refresh_wallet_usecase.dart';

part 'wallet_state.dart';

class WalletCubit extends Cubit<WalletState> {
  final GetWalletBalanceUseCase _getBalance;
  final RefreshWalletUseCase _refreshWallet;

  WalletCubit({
    required GetWalletBalanceUseCase getBalance,
    required RefreshWalletUseCase refreshWallet,
  })  : _getBalance = getBalance,
        _refreshWallet = refreshWallet,
        super(WalletInitial());

  /// Charge le wallet depuis le cache ou l'API
  Future<void> loadWallet({bool forceRefresh = false}) async {
    emit(WalletLoading());

    final result = await _getBalance(forceRefresh: forceRefresh);

    result.fold(
      (failure) => emit(WalletError(failure.userMessage)),
      (wallet) => emit(WalletLoaded(wallet)),
    );
  }

  /// Rafraîchit le wallet depuis l'API
  Future<void> refreshWallet() async {
    // Garder l'ancien état pendant le refresh
    final currentState = state;

    final result = await _refreshWallet();

    result.fold(
      (failure) {
        // Si erreur, retourner à l'ancien état
        if (currentState is WalletLoaded) {
          emit(currentState);
        } else {
          emit(WalletError(failure.userMessage));
        }
      },
      (wallet) => emit(WalletLoaded(wallet)),
    );
  }

  /// Réinitialise l'état
  void reset() {
    emit(WalletInitial());
  }
}
```

```dart
// lib/src/features/wallet/presentation/cubit/wallet_state.dart
part of 'wallet_cubit.dart';

abstract class WalletState extends Equatable {
  const WalletState();

  @override
  List<Object?> get props => [];
}

class WalletInitial extends WalletState {}

class WalletLoading extends WalletState {}

class WalletLoaded extends WalletState {
  final Wallet wallet;

  const WalletLoaded(this.wallet);

  @override
  List<Object?> get props => [wallet];
}

class WalletError extends WalletState {
  final String message;

  const WalletError(this.message);

  @override
  List<Object?> get props => [message];
}
```

**Usage dans l'UI :**

```dart
// lib/src/features/wallet/presentation/screens/wallet_screen.dart
class WalletScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<WalletCubit>()..loadWallet(),
      child: Scaffold(
        appBar: AppBar(
          title: Text('Mon Portefeuille'),
          actions: [
            IconButton(
              icon: Icon(Icons.refresh),
              onPressed: () => context.read<WalletCubit>().refreshWallet(),
            ),
          ],
        ),
        body: BlocBuilder<WalletCubit, WalletState>(
          builder: (context, state) {
            if (state is WalletLoading) {
              return Center(child: CircularProgressIndicator());
            }

            if (state is WalletError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error, color: Colors.red, size: 64),
                    SizedBox(height: 16),
                    Text(state.message),
                    SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<WalletCubit>().loadWallet(),
                      child: Text('Réessayer'),
                    ),
                  ],
                ),
              );
            }

            if (state is WalletLoaded) {
              final wallet = state.wallet;
              return Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Solde', style: Theme.of(context).textTheme.titleLarge),
                    SizedBox(height: 8),
                    Text(
                      '${wallet.balance.toStringAsFixed(2)} ${wallet.currency}',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                  ],
                ),
              );
            }

            return SizedBox();
          },
        ),
      ),
    );
  }
}
```

---

### 2. Authentication Cubit

```dart
// lib/src/features/authentication/presentation/cubit/auth_cubit.dart
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/features/authentication/domain/usecases/register_client_usecase.dart';
import 'package:welloo_sdk/src/features/authentication/domain/usecases/logout_usecase.dart';
import 'package:welloo_sdk/src/features/authentication/domain/usecases/get_current_client_usecase.dart';
import 'package:welloo_sdk/src/features/authentication/domain/usecases/check_user_registered_usecase.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final RegisterClientUseCase _registerClient;
  final LogoutUseCase _logout;
  final GetCurrentClientUseCase _getCurrentClient;
  final CheckUserRegisteredUseCase _checkRegistered;

  AuthCubit({
    required RegisterClientUseCase registerClient,
    required LogoutUseCase logout,
    required GetCurrentClientUseCase getCurrentClient,
    required CheckUserRegisteredUseCase checkRegistered,
  })  : _registerClient = registerClient,
        _logout = logout,
        _getCurrentClient = getCurrentClient,
        _checkRegistered = checkRegistered,
        super(AuthInitial());

  /// Vérifie si l'utilisateur est déjà enregistré
  Future<void> checkRegistration() async {
    emit(AuthLoading());

    final result = await _checkRegistered();

    await result.fold(
      (failure) async => emit(AuthError(failure.userMessage)),
      (isRegistered) async {
        if (isRegistered) {
          await _loadCurrentClient();
        } else {
          emit(AuthNotRegistered());
        }
      },
    );
  }

  /// Enregistre un nouveau client avec ses tokens
  Future<void> register({
    required String accessToken,
    required String refreshToken,
  }) async {
    emit(AuthLoading());

    final result = await _registerClient(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    result.fold(
      (failure) => emit(AuthError(failure.userMessage)),
      (client) => emit(AuthAuthenticated(client)),
    );
  }

  /// Déconnecte l'utilisateur
  Future<void> logout() async {
    emit(AuthLoading());

    final result = await _logout();

    result.fold(
      (failure) => emit(AuthError(failure.userMessage)),
      (_) => emit(AuthUnauthenticated()),
    );
  }

  /// Charge le client actuel
  Future<void> _loadCurrentClient() async {
    final result = await _getCurrentClient();

    result.fold(
      (failure) => emit(AuthError(failure.userMessage)),
      (client) => emit(AuthAuthenticated(client)),
    );
  }

  /// Réinitialise l'état
  void reset() {
    emit(AuthInitial());
  }
}
```

```dart
// lib/src/features/authentication/presentation/cubit/auth_state.dart
part of 'auth_cubit.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthNotRegistered extends AuthState {}

class AuthAuthenticated extends AuthState {
  final Client client;

  const AuthAuthenticated(this.client);

  @override
  List<Object?> get props => [client];
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
```

---

### 3. Transaction Cubit

```dart
// lib/src/features/transactions/presentation/cubit/transaction_cubit.dart
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_request.dart';
import 'package:welloo_sdk/src/features/transactions/domain/entities/transaction_result.dart';
import 'package:welloo_sdk/src/features/transactions/domain/usecases/process_deposit_usecase.dart';
import 'package:welloo_sdk/src/features/transactions/domain/usecases/process_transfer_usecase.dart';
import 'package:welloo_sdk/src/features/transactions/domain/usecases/process_payment_usecase.dart';
import 'package:welloo_sdk/src/features/providers/models/provider_metadata.dart';
import 'package:welloo_sdk/src/shared/repo/provider_repo.dart';

part 'transaction_state.dart';

class TransactionCubit extends Cubit<TransactionState> {
  final ProcessDepositUseCase? _processDeposit;
  final ProcessTransferUseCase? _processTransfer;
  final ProcessPaymentUseCase? _processPayment;
  final ProviderRepository _providerRepo;

  TransactionCubit({
    ProcessDepositUseCase? processDeposit,
    ProcessTransferUseCase? processTransfer,
    ProcessPaymentUseCase? processPayment,
    required ProviderRepository providerRepo,
  })  : _processDeposit = processDeposit,
        _processTransfer = processTransfer,
        _processPayment = processPayment,
        _providerRepo = providerRepo,
        super(TransactionInitial());

  // Flow data
  String? _selectedProviderCode;
  double? _amount;
  String? _phoneNumber;
  List<ProviderMetadata> _providers = [];

  // Getters
  List<ProviderMetadata> get providers => _providers;
  String? get selectedProviderCode => _selectedProviderCode;
  double? get amount => _amount;
  String? get phoneNumber => _phoneNumber;

  /// Charge les providers disponibles
  Future<void> loadProviders() async {
    emit(TransactionLoadingProviders());

    final providers = await _providerRepo.getAvailableProviders();
    _providers = providers;

    emit(TransactionProvidersLoaded(providers));
  }

  /// Sélectionne un provider
  void selectProvider(String providerCode) {
    _selectedProviderCode = providerCode;
    emit(TransactionProviderSelected(providerCode));
  }

  /// Définit le montant
  void setAmount(double amount) {
    _amount = amount;
    emit(TransactionAmountSet(amount));
  }

  /// Définit le numéro de téléphone
  void setPhoneNumber(String phone) {
    _phoneNumber = phone;
    emit(TransactionPhoneSet(phone));
  }

  /// Traite un dépôt
  Future<void> processDeposit(DepositRequest request) async {
    if (_processDeposit == null) {
      emit(TransactionError('ProcessDepositUseCase not provided'));
      return;
    }

    emit(TransactionProcessing());

    final result = await _processDeposit!(request);

    result.fold(
      (failure) => emit(TransactionError(failure.userMessage)),
      (transactionResult) => emit(TransactionSuccess(transactionResult)),
    );
  }

  /// Traite un transfert
  Future<void> processTransfer(TransferRequest request) async {
    if (_processTransfer == null) {
      emit(TransactionError('ProcessTransferUseCase not provided'));
      return;
    }

    emit(TransactionProcessing());

    final result = await _processTransfer!(request);

    result.fold(
      (failure) => emit(TransactionError(failure.userMessage)),
      (transactionResult) => emit(TransactionSuccess(transactionResult)),
    );
  }

  /// Traite un paiement
  Future<void> processPayment(PaymentRequest request) async {
    if (_processPayment == null) {
      emit(TransactionError('ProcessPaymentUseCase not provided'));
      return;
    }

    emit(TransactionProcessing());

    final result = await _processPayment!(request);

    result.fold(
      (failure) => emit(TransactionError(failure.userMessage)),
      (transactionResult) => emit(TransactionSuccess(transactionResult)),
    );
  }

  /// Réinitialise la transaction
  void reset() {
    _selectedProviderCode = null;
    _amount = null;
    _phoneNumber = null;
    emit(TransactionInitial());
  }
}
```

```dart
// lib/src/features/transactions/presentation/cubit/transaction_state.dart
part of 'transaction_cubit.dart';

abstract class TransactionState extends Equatable {
  const TransactionState();

  @override
  List<Object?> get props => [];
}

class TransactionInitial extends TransactionState {}

class TransactionLoadingProviders extends TransactionState {}

class TransactionProvidersLoaded extends TransactionState {
  final List<ProviderMetadata> providers;

  const TransactionProvidersLoaded(this.providers);

  @override
  List<Object?> get props => [providers];
}

class TransactionProviderSelected extends TransactionState {
  final String providerCode;

  const TransactionProviderSelected(this.providerCode);

  @override
  List<Object?> get props => [providerCode];
}

class TransactionAmountSet extends TransactionState {
  final double amount;

  const TransactionAmountSet(this.amount);

  @override
  List<Object?> get props => [amount];
}

class TransactionPhoneSet extends TransactionState {
  final String phoneNumber;

  const TransactionPhoneSet(this.phoneNumber);

  @override
  List<Object?> get props => [phoneNumber];
}

class TransactionProcessing extends TransactionState {}

class TransactionSuccess extends TransactionState {
  final TransactionResult result;

  const TransactionSuccess(this.result);

  @override
  List<Object?> get props => [result];
}

class TransactionError extends TransactionState {
  final String message;

  const TransactionError(this.message);

  @override
  List<Object?> get props => [message];
}
```

---

### 4. Contact Cubit

```dart
// lib/src/features/contacts/presentation/cubit/contact_cubit.dart
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:welloo_sdk/src/features/contacts/domain/entities/contact.dart';
import 'package:welloo_sdk/src/features/contacts/domain/usecases/get_contacts_usecase.dart';
import 'package:welloo_sdk/src/features/contacts/domain/usecases/search_contacts_usecase.dart';

part 'contact_state.dart';

class ContactCubit extends Cubit<ContactState> {
  final GetContactsUseCase _getContacts;
  final SearchContactsUseCase _searchContacts;

  ContactCubit({
    required GetContactsUseCase getContacts,
    required SearchContactsUseCase searchContacts,
  })  : _getContacts = getContacts,
        _searchContacts = searchContacts,
        super(ContactInitial());

  List<Contact> _allContacts = [];
  List<Contact> _filteredContacts = [];
  Set<Contact> _selectedContacts = {};
  String _searchQuery = '';

  // Getters
  List<Contact> get allContacts => _allContacts;
  List<Contact> get filteredContacts => _filteredContacts;
  Set<Contact> get selectedContacts => _selectedContacts;
  int get selectedCount => _selectedContacts.length;

  /// Charge les contacts
  Future<void> loadContacts({bool forceRefresh = false}) async {
    emit(ContactLoading());

    final result = await _getContacts(forceRefresh: forceRefresh);

    result.fold(
      (failure) => emit(ContactError(failure.userMessage)),
      (contacts) {
        _allContacts = contacts;
        _filteredContacts = contacts;
        emit(ContactLoaded(contacts, contacts, _selectedContacts));
      },
    );
  }

  /// Recherche dans les contacts
  void searchContacts(String query) {
    _searchQuery = query;

    if (_allContacts.isEmpty) return;

    _filteredContacts = _searchContacts(_allContacts, query);

    emit(ContactLoaded(_allContacts, _filteredContacts, _selectedContacts));
  }

  /// Sélectionne/désélectionne un contact
  void toggleSelection(Contact contact) {
    if (_selectedContacts.contains(contact)) {
      _selectedContacts.remove(contact);
    } else {
      _selectedContacts.add(contact);
    }

    emit(ContactLoaded(_allContacts, _filteredContacts, _selectedContacts));
  }

  /// Sélectionne tous les contacts visibles
  void selectAll() {
    _selectedContacts.addAll(_filteredContacts);
    emit(ContactLoaded(_allContacts, _filteredContacts, _selectedContacts));
  }

  /// Désélectionne tous les contacts
  void deselectAll() {
    _selectedContacts.clear();
    emit(ContactLoaded(_allContacts, _filteredContacts, _selectedContacts));
  }

  /// Vérifie si un contact est sélectionné
  bool isSelected(Contact contact) {
    return _selectedContacts.contains(contact);
  }

  /// Réinitialise
  void reset() {
    _allContacts = [];
    _filteredContacts = [];
    _selectedContacts = {};
    _searchQuery = '';
    emit(ContactInitial());
  }
}
```

```dart
// lib/src/features/contacts/presentation/cubit/contact_state.dart
part of 'contact_cubit.dart';

abstract class ContactState extends Equatable {
  const ContactState();

  @override
  List<Object?> get props => [];
}

class ContactInitial extends ContactState {}

class ContactLoading extends ContactState {}

class ContactLoaded extends ContactState {
  final List<Contact> allContacts;
  final List<Contact> filteredContacts;
  final Set<Contact> selectedContacts;

  const ContactLoaded(
    this.allContacts,
    this.filteredContacts,
    this.selectedContacts,
  );

  @override
  List<Object?> get props => [allContacts, filteredContacts, selectedContacts];
}

class ContactError extends ContactState {
  final String message;

  const ContactError(this.message);

  @override
  List<Object?> get props => [message];
}
```

---

## 🔧 Dependency Injection avec Cubit

### Mise à jour des fichiers d'injection

```dart
// lib/src/features/wallet/di/wallet_injection.dart
import 'package:get_it/get_it.dart';
import 'package:welloo_sdk/src/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:welloo_sdk/src/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:welloo_sdk/src/features/wallet/domain/usecases/get_wallet_balance_usecase.dart';
import 'package:welloo_sdk/src/features/wallet/domain/usecases/refresh_wallet_usecase.dart';
import 'package:welloo_sdk/src/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:welloo_sdk/src/features/wallet/data/datasources/i_wallet_data_source.dart';
import 'package:welloo_sdk/src/features/wallet/data/datasources/wallet_remote_datasource.dart';
import 'package:welloo_sdk/src/features/wallet/data/datasources/mock_wallet_remote_datasource.dart';
import 'package:welloo_sdk/src/shared/config/sdk_config.dart';

class WalletInjection {
  static void init(GetIt sl) {
    // Cubit (Factory - nouvelle instance à chaque fois)
    sl.registerFactory(
      () => WalletCubit(
        getBalance: sl<GetWalletBalanceUseCase>(),
        refreshWallet: sl<RefreshWalletUseCase>(),
      ),
    );

    // UseCases
    sl.registerLazySingleton(
      () => GetWalletBalanceUseCase(
        sl<WalletRepository>(),
        sl<INetworkInfo>(),
      ),
    );

    sl.registerLazySingleton(
      () => RefreshWalletUseCase(
        sl<WalletRepository>(),
        sl<INetworkInfo>(),
      ),
    );

    // Repository
    sl.registerLazySingleton<WalletRepository>(
      () => WalletRepositoryImpl(
        remoteDataSource: sl<IWalletDataSource>(),
        localStorage: sl<IClientLocalStorageService>(),
        networkInfo: sl<INetworkInfo>(),
      ),
    );

    // DataSources
    if (SdkConfig.mockMode) {
      sl.registerLazySingleton<IWalletDataSource>(
        () => MockWalletRemoteDataSource(),
      );
    } else {
      sl.registerLazySingleton<IWalletDataSource>(
        () => WalletRemoteDataSource(
          apiClient: sl<AuthenticatedApiClient>(),
        ),
      );
    }
  }
}
```

```dart
// lib/src/features/authentication/di/authentication_injection.dart
class AuthenticationInjection {
  static void init(GetIt sl) {
    // Cubit
    sl.registerFactory(
      () => AuthCubit(
        registerClient: sl<RegisterClientUseCase>(),
        logout: sl<LogoutUseCase>(),
        getCurrentClient: sl<GetCurrentClientUseCase>(),
        checkRegistered: sl<CheckUserRegisteredUseCase>(),
      ),
    );

    // UseCases
    sl.registerLazySingleton(() => RegisterClientUseCase(sl()));
    sl.registerLazySingleton(() => LogoutUseCase(sl()));
    sl.registerLazySingleton(() => GetCurrentClientUseCase(sl()));
    sl.registerLazySingleton(() => CheckUserRegisteredUseCase(sl()));

    // Repository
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
}
```

---

## 🎨 Utilisation dans l'UI

### Pattern 1: BlocProvider + BlocBuilder

```dart
class WalletScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<WalletCubit>()..loadWallet(),
      child: Scaffold(
        appBar: AppBar(title: Text('Portefeuille')),
        body: BlocBuilder<WalletCubit, WalletState>(
          builder: (context, state) {
            // UI selon l'état
          },
        ),
      ),
    );
  }
}
```

### Pattern 2: BlocListener (événements ponctuels)

```dart
BlocListener<TransactionCubit, TransactionState>(
  listener: (context, state) {
    if (state is TransactionSuccess) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Transaction réussie')),
      );
    }

    if (state is TransactionError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.message),
          backgroundColor: Colors.red,
        ),
      );
    }
  },
  child: BlocBuilder<TransactionCubit, TransactionState>(
    builder: (context, state) {
      // UI
    },
  ),
)
```

### Pattern 3: BlocConsumer (combine listener + builder)

```dart
BlocConsumer<TransactionCubit, TransactionState>(
  listener: (context, state) {
    // Événements ponctuels (navigation, snackbar)
  },
  builder: (context, state) {
    // UI
  },
)
```

### Pattern 4: BlocSelector (rebuild optimisé)

```dart
// Ne rebuild que si le solde change
BlocSelector<WalletCubit, WalletState, double?>(
  selector: (state) {
    if (state is WalletLoaded) return state.wallet.balance;
    return null;
  },
  builder: (context, balance) {
    if (balance == null) return SizedBox();
    return Text('${balance.toStringAsFixed(2)} FCFA');
  },
)
```

---

## 🧪 Tests avec Cubit

### Configuration

```yaml
# pubspec.yaml (dev_dependencies)
dev_dependencies:
  flutter_test:
    sdk: flutter
  bloc_test: ^9.1.0
  mocktail: ^1.0.0
```

### Exemple de Test

```dart
// test/features/wallet/presentation/cubit/wallet_cubit_test.dart
import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:welloo_sdk/src/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:welloo_sdk/src/features/wallet/domain/entities/wallet.dart';
import 'package:welloo_sdk/src/features/wallet/domain/usecases/get_wallet_balance_usecase.dart';
import 'package:welloo_sdk/src/features/wallet/domain/usecases/refresh_wallet_usecase.dart';
import 'package:welloo_sdk/src/shared/errors/app_failures.dart';

// Mocks
class MockGetWalletBalanceUseCase extends Mock implements GetWalletBalanceUseCase {}
class MockRefreshWalletUseCase extends Mock implements RefreshWalletUseCase {}

void main() {
  late WalletCubit cubit;
  late MockGetWalletBalanceUseCase mockGetBalance;
  late MockRefreshWalletUseCase mockRefresh;

  setUp(() {
    mockGetBalance = MockGetWalletBalanceUseCase();
    mockRefresh = MockRefreshWalletUseCase();
    cubit = WalletCubit(
      getBalance: mockGetBalance,
      refreshWallet: mockRefresh,
    );
  });

  tearDown(() {
    cubit.close();
  });

  group('WalletCubit', () {
    final wallet = Wallet(
      id: '1',
      balance: 1000.0,
      currency: 'FCFA',
      telephone: '0123456789',
    );

    test('état initial est WalletInitial', () {
      expect(cubit.state, WalletInitial());
    });

    blocTest<WalletCubit, WalletState>(
      'loadWallet émet [WalletLoading, WalletLoaded] quand succès',
      build: () {
        when(() => mockGetBalance(forceRefresh: any(named: 'forceRefresh')))
            .thenAnswer((_) async => Right(wallet));
        return cubit;
      },
      act: (cubit) => cubit.loadWallet(),
      expect: () => [
        WalletLoading(),
        WalletLoaded(wallet),
      ],
      verify: (_) {
        verify(() => mockGetBalance(forceRefresh: false)).called(1);
      },
    );

    blocTest<WalletCubit, WalletState>(
      'loadWallet émet [WalletLoading, WalletError] quand échec',
      build: () {
        when(() => mockGetBalance(forceRefresh: any(named: 'forceRefresh')))
            .thenAnswer((_) async => Left(NetworkFailure('Pas de connexion')));
        return cubit;
      },
      act: (cubit) => cubit.loadWallet(),
      expect: () => [
        WalletLoading(),
        WalletError('Pas de connexion'),
      ],
    );

    blocTest<WalletCubit, WalletState>(
      'loadWallet avec forceRefresh=true appelle le usecase avec ce paramètre',
      build: () {
        when(() => mockGetBalance(forceRefresh: true))
            .thenAnswer((_) async => Right(wallet));
        return cubit;
      },
      act: (cubit) => cubit.loadWallet(forceRefresh: true),
      verify: (_) {
        verify(() => mockGetBalance(forceRefresh: true)).called(1);
      },
    );

    blocTest<WalletCubit, WalletState>(
      'refreshWallet garde l\'ancien état si erreur',
      build: () {
        when(() => mockRefresh())
            .thenAnswer((_) async => Left(NetworkFailure('Erreur')));
        return cubit;
      },
      seed: () => WalletLoaded(wallet),
      act: (cubit) => cubit.refreshWallet(),
      expect: () => [
        WalletLoaded(wallet), // Retour à l'ancien état
      ],
    );

    blocTest<WalletCubit, WalletState>(
      'reset réinitialise l\'état à WalletInitial',
      build: () => cubit,
      seed: () => WalletLoaded(wallet),
      act: (cubit) => cubit.reset(),
      expect: () => [WalletInitial()],
    );
  });
}
```

**Avantages des tests avec Cubit :**
- ✅ Tests déclaratifs et lisibles
- ✅ Vérification des transitions d'état
- ✅ Mock simple avec mocktail
- ✅ Couverture complète en quelques lignes

---

## 🎯 Debugging avec Cubit Observer

```dart
// lib/src/shared/cubit/app_cubit_observer.dart
import 'dart:developer';
import 'package:bloc/bloc.dart';

class AppCubitObserver extends BlocObserver {
  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);
    log('🟢 Cubit créé: ${bloc.runtimeType}');
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    log('🔄 ${bloc.runtimeType} | ${change.currentState} → ${change.nextState}');
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    log('❌ Erreur dans ${bloc.runtimeType}: $error');
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onClose(BlocBase bloc) {
    super.onClose(bloc);
    log('🔴 Cubit fermé: ${bloc.runtimeType}');
  }
}

// lib/src/welloo_sdk.dart (ou main de l'example)
class WellooSdk {
  static Future<void> init({bool mockMode = false}) async {
    if (!_initialized) {
      // Activer l'observer Cubit
      Bloc.observer = AppCubitObserver();

      await Dependencies.init(mockMode: mockMode);
      _initialized = true;
    }
  }
}
```

**Console output :**
```
🟢 Cubit créé: WalletCubit
🔄 WalletCubit | WalletInitial → WalletLoading
🔄 WalletCubit | WalletLoading → WalletLoaded(balance: 1000.0)
```

---

## 📋 Checklist de Migration ChangeNotifier → Cubit

### Feature: Wallet
- [ ] Créer `wallet_cubit.dart` et `wallet_state.dart`
- [ ] Implémenter les méthodes: `loadWallet()`, `refreshWallet()`, `reset()`
- [ ] Mettre à jour DI: `registerFactory(() => WalletCubit(...))`
- [ ] Remplacer `ListenableBuilder` par `BlocBuilder` dans l'UI
- [ ] Supprimer l'ancien `WalletController`
- [ ] Écrire les tests avec `bloc_test`

### Feature: Authentication
- [ ] Créer `auth_cubit.dart` et `auth_state.dart`
- [ ] Implémenter: `checkRegistration()`, `register()`, `logout()`, `reset()`
- [ ] Mettre à jour DI
- [ ] Mettre à jour l'UI
- [ ] Tests

### Feature: Transactions
- [ ] Créer `transaction_cubit.dart` et `transaction_state.dart`
- [ ] Implémenter: `loadProviders()`, `selectProvider()`, `processDeposit()`, etc.
- [ ] Créer `deposit_cubit.dart` (étend TransactionCubit si besoin)
- [ ] Créer `multi_transfer_cubit.dart`
- [ ] Mettre à jour DI
- [ ] Mettre à jour TransactionFlow
- [ ] Tests

### Feature: Contacts
- [ ] Créer `contact_cubit.dart` et `contact_state.dart`
- [ ] Implémenter: `loadContacts()`, `searchContacts()`, `toggleSelection()`, etc.
- [ ] Mettre à jour DI
- [ ] Mettre à jour ContactSelectionBottomSheet
- [ ] Tests

---

## 🚀 Ordre de Migration Recommandé

### Semaine 1: Wallet (Simple)
1. Créer WalletCubit
2. Mettre à jour DI
3. Tester manuellement
4. Écrire tests unitaires
5. Supprimer WalletController

### Semaine 2: Authentication
1. Créer AuthCubit
2. Mettre à jour DI
3. Mettre à jour WellooSdk (méthodes d'auth)
4. Tests

### Semaine 3: Contacts
1. Créer ContactCubit
2. Mettre à jour widgets contacts
3. Tests

### Semaine 4: Transactions
1. Créer TransactionCubit de base
2. Créer DepositCubit
3. Créer MultiTransferCubit
4. Mettre à jour TransactionFlow
5. Tests

---

## 📊 Comparaison Finale

| Critère | ChangeNotifier | **Cubit** ✅ |
|---------|---------------|-------------|
| Simplicité | ✅ Simple | ✅ **Simple** |
| Boilerplate | ⚠️ Moyen | ✅ **Minimal** |
| Performance | ⚠️ Moyen | ✅ **Excellent** |
| Tests | ⚠️ Complexe | ✅ **Super simple** |
| Debugging | ❌ Limité | ✅ **Time-travel** |
| Thread-safe | ❌ Non | ✅ **Oui** |
| Events ponctuels | ❌ Non | ✅ **BlocListener** |
| Traçabilité | ❌ Non | ✅ **Oui** |

---

## Résumé

**Cubit = Bloc sans Events = Best of both worlds !**

✅ **Simplicité** : Méthodes directes comme ChangeNotifier
✅ **Puissance** : Tous les avantages de Bloc (time-travel, tests, etc.)
✅ **Performance** : Rebuilds optimisés automatiquement
✅ **Déjà installé** : Pas besoin d'ajouter de dépendance

**Architecture unifiée :**
```
Widget → Cubit.method() → UseCase → Repository → DataSource
Widget ← Cubit.emit()   ← Either  ← Data
```

**Migration progressive possible feature par feature !**
