# Architecture du Welloo SDK

## 🏗️ Vue d'ensemble

Le Welloo SDK suit les principes de **Clean Architecture** avec une séparation claire en couches et le respect des principes **SOLID**.

```
┌─────────────────────────────────────────────────────────────────┐
│                     APPLICATION LAYER                           │
│                     (Point d'entrée)                            │
│  ┌───────────────────────────────────────────────────────────┐ │
│  │                      WellooSdk                             │ │
│  │  - init()                                                  │ │
│  │  - registerClient()                                        │ │
│  │  - logout()                                                │ │
│  │  - initDeposit()                                           │ │
│  │  - initPayment()                                           │ │
│  │  - initTransfer()                                          │ │
│  └───────────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
                              │
                    ┌─────────┴─────────┐
                    │                   │
                    ▼                   ▼
┌─────────────────────────────────────────────────────────────────┐
│                      DOMAIN LAYER                               │
│                   (Business Logic)                              │
│  ┌──────────────────────┐      ┌──────────────────────────┐   │
│  │  AuthRepository      │      │  ProviderRepository      │   │
│  │  ─────────────────   │      │  ─────────────────────   │   │
│  │  • registerClient()  │      │  • initialize()          │   │
│  │  • logout()          │      │  • refresh()             │   │
│  │  • isUserRegistered()│      │  • getProvidersFor()     │   │
│  │  • getCurrentClient()│      │  • getProvider()         │   │
│  │  • getCurrentWallet()│      │  • findProviderFor()     │   │
│  │  • ensureRegistered()│      │                          │   │
│  └──────────────────────┘      └──────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
           │                               │
           │                               │
           ▼                               ▼
┌─────────────────────────────────────────────────────────────────┐
│                   DATA / SERVICE LAYER                          │
│                (Services techniques)                            │
│  ┌───────────────────────┐  ┌────────────────────────────┐    │
│  │ AuthTokenService      │  │ClientLocalStorageService   │    │
│  │ ──────────────────    │  │──────────────────────────  │    │
│  │ • getValidAccessToken()│ │ • saveClient()             │    │
│  │ • saveTokens()        │  │ • getClient()              │    │
│  │ • updateAccessToken() │  │ • getWallet()              │    │
│  │ • getRefreshToken()   │  │ • isUserRegistered()       │    │
│  │ • clearTokens()       │  │ • clear()                  │    │
│  └───────────────────────┘  └────────────────────────────┘    │
│                                                                 │
│  ┌─────────────────────────────────────────────────────────┐  │
│  │          Provider Services (Implementations)            │  │
│  │  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐   │  │
│  │  │WaveProvider  │ │MtnProvider   │ │WelloProvider │   │  │
│  │  │Service       │ │Service       │ │Service       │   │  │
│  │  └──────────────┘ └──────────────┘ └──────────────┘   │  │
│  └─────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
           │                               │
           │                               │
           ▼                               ▼
┌─────────────────────────────────────────────────────────────────┐
│                   INFRASTRUCTURE LAYER                          │
│              (External dependencies & I/O)                      │
│  ┌──────────────────┐  ┌─────────────────────────────────┐    │
│  │SharedPreferences │  │  Remote Data Sources            │    │
│  │                  │  │  ┌────────────────────────────┐ │    │
│  │ (Local Storage)  │  │  │AuthenticationRemoteDataSource│   │
│  └──────────────────┘  │  │• getUserInfo()            │ │    │
│                        │  └────────────────────────────┘ │    │
│  ┌──────────────────┐  │  ┌────────────────────────────┐ │    │
│  │   ApiClient      │  │  │ProvidersRemoteDataSource   │ │    │
│  │                  │  │  │• getProvidersMetaData()    │ │    │
│  │ (HTTP Wrapper)   │  │  └────────────────────────────┘ │    │
│  └──────────────────┘  └─────────────────────────────────┘    │
│                                                                 │
│  ┌──────────────────┐  ┌─────────────────────────────────┐    │
│  │  Connectivity    │  │       http.Client               │    │
│  │  Service         │  │                                 │    │
│  └──────────────────┘  └─────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📦 Architecture par Feature

### **Feature: Authentication**

```
┌─────────────────────────────────────────────────────────┐
│                  AUTHENTICATION                         │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  DOMAIN:                                                │
│    └─ AuthRepository                                    │
│                                                         │
│  DATA/SERVICES:                                         │
│    ├─ AuthTokenService (tokens)                        │
│    ├─ ClientLocalStorageService (client/wallet)        │
│    └─ AuthenticationRemoteDataSource (API calls)       │
│                                                         │
│  DI:                                                    │
│    └─ AuthenticationInjection                          │
└─────────────────────────────────────────────────────────┘
```

**Responsabilités :**
- `AuthRepository` : Gestion métier de l'authentification (register, logout, user info)
- `AuthTokenService` : Gestion technique des tokens JWT (get, save, refresh, clear)
- `ClientLocalStorageService` : Persistance des données client et wallet
- `AuthenticationRemoteDataSource` : Appels API d'authentification

---

### **Feature: Providers**

```
┌─────────────────────────────────────────────────────────┐
│                    PROVIDERS                            │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  DOMAIN:                                                │
│    └─ ProviderRepository                               │
│                                                         │
│  DATA:                                                  │
│    ├─ ProvidersRemoteDataSource (API calls)            │
│    └─ ProviderMetadata (models)                        │
│                                                         │
│  SERVICES:                                              │
│    ├─ IProviderService (interface)                     │
│    ├─ WaveProviderService                              │
│    ├─ MtnProviderService                               │
│    └─ WelloProviderService                             │
│                                                         │
│  DI:                                                    │
│    └─ ProvidersInjection                               │
└─────────────────────────────────────────────────────────┘
```

**Responsabilités :**
- `ProviderRepository` : Discovery et matching des providers
- `ProvidersRemoteDataSource` : Fetch des métadonnées providers depuis l'API
- `IProviderService` : Interface pour les implémentations providers
- `WaveProviderService`, `MtnProviderService`, `WelloProviderService` : Implémentations concrètes

---

### **Feature: Transactions**

```
┌─────────────────────────────────────────────────────────┐
│                  TRANSACTIONS                           │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  VIEWS:                                                 │
│    ├─ TransactionFlow (main UI)                        │
│    ├─ TransactionController (state management)         │
│    └─ Steps:                                            │
│        ├─ ProviderSelectorStep                         │
│        ├─ PhoneInputStep                               │
│        ├─ RecipientInputStep                           │
│        ├─ DepositAmountInputStep                       │
│        ├─ TransferAmountInputStep                      │
│        └─ ProcessingStep                               │
│                                                         │
│  DOMAIN:                                                │
│    ├─ TransactionRequest (entities)                    │
│    │   ├─ DepositRequest                               │
│    │   ├─ PaymentRequest                               │
│    │   └─ TransferRequest                              │
│    ├─ TransactionResult                                │
│    └─ TransactionType                                  │
│                                                         │
│  DI:                                                    │
│    └─ TransactionsInjection                            │
└─────────────────────────────────────────────────────────┘
```

**Responsabilités :**
- `TransactionFlow` : UI principale du flux de transaction
- `TransactionController` : State management (ChangeNotifier)
- Steps : Étapes du flux (sélection provider, montant, etc.)
- Entities : Modèles de domaine pour les transactions

---

### **Feature: Contacts**

```
┌─────────────────────────────────────────────────────────┐
│                    CONTACTS                             │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  VIEWS:                                                 │
│    ├─ ContactSelectionBottomsheet                      │
│    └─ ContactListItem                                  │
│                                                         │
│  DOMAIN:                                                │
│    ├─ Contact (entity)                                 │
│    └─ ContactsRepository                               │
│                                                         │
│  DATA:                                                  │
│    └─ ContactsDataSource (phone contacts)              │
│                                                         │
│  DI:                                                    │
│    └─ ContactsInjection                                │
└─────────────────────────────────────────────────────────┘
```

---

## 🔄 Flux de données

### **1. Initialisation du SDK**

```
User App
  │
  └─> WellooSdk.init()
        │
        └─> Dependencies.init()
              ├─> AuthenticationInjection.init()
              │     ├─ Register SharedPreferences
              │     ├─ Register AuthTokenService
              │     ├─ Register ClientLocalStorageService
              │     ├─ Register AuthenticationRemoteDataSource
              │     └─ Register AuthRepository
              │
              ├─> ProvidersInjection.init()
              │     ├─ Register ProvidersRemoteDataSource
              │     ├─ Register WaveProviderService
              │     ├─ Register MtnProviderService
              │     ├─ Register WelloProviderService
              │     └─ Register ProviderRepository
              │
              ├─> TransactionsInjection.init()
              │
              └─> ContactsInjection.init()
```

---

### **2. Enregistrement utilisateur**

```
User App
  │
  └─> WellooSdk().registerClient(accessToken, refreshToken)
        │
        └─> AuthRepository.registerClient()
              │
              ├─> AuthenticationRemoteDataSource.getUserInfo(token)
              │     └─> ApiClient.get('/api/user/me')
              │           └─> HTTP Call → Backend
              │
              ├─> AuthTokenService.saveTokens(access, refresh)
              │     └─> SharedPreferences.setString()
              │
              └─> ClientLocalStorageService.saveClient(client)
                    └─> SharedPreferences.setString()
```

---

### **3. Flux de transaction (Exemple: Dépôt)**

```
User App
  │
  └─> WellooSdk().initDeposit(context)
        │
        ├─> AuthRepository.ensureUserRegistered()
        │     └─> ClientLocalStorageService.isUserRegistered()
        │
        ├─> AuthRepository.getCurrentWallet()
        │     └─> ClientLocalStorageService.getWallet()
        │
        └─> Navigate to TransactionFlow
              │
              └─> TransactionController.loadProviders()
                    │
                    └─> ProviderRepository.initialize()
                          │
                          ├─> AuthTokenService.getValidAccessToken()
                          │     └─> SharedPreferences.getString()
                          │
                          └─> ProvidersRemoteDataSource.getProvidersMetaData()
                                └─> HTTP GET /api/operateurs/groupe
                                      │
                                      └─> Backend returns providers list
                                            │
                                            └─> ProviderRepository matches with local services
                                                  ├─ WaveProviderService
                                                  ├─ MtnProviderService
                                                  └─ WelloProviderService
```

---

### **4. Traitement d'une transaction**

```
User selects provider + enters data
  │
  └─> TransactionController.process(request)
        │
        └─> ProviderRepository.findProviderFor(request)
              │
              └─> Selected ProviderService.process(request)
                    │
                    ├─> AuthTokenService.getValidAccessToken()
                    │
                    └─> ApiClient.post('/api/transaction')
                          │
                          └─> Backend processes transaction
                                │
                                └─> Return TransactionResult
```

---

## 🎯 Dépendances entre couches

```
┌─────────────────────────────────────────────────────────┐
│              DEPENDENCY FLOW                            │
└─────────────────────────────────────────────────────────┘

WellooSdk
  ├─> AuthRepository
  │     ├─> ClientLocalStorageService → SharedPreferences
  │     ├─> AuthTokenService → SharedPreferences
  │     └─> AuthenticationRemoteDataSource → ApiClient
  │
  └─> ProviderRepository
        ├─> AuthTokenService → SharedPreferences
        ├─> ProvidersRemoteDataSource → http.Client
        └─> Provider Services
              └─> ApiClient

ApiClient
  ├─> http.Client
  └─> ConnectivityService → Connectivity

TransactionFlow
  ├─> TransactionController
  │     └─> ProviderRepository
  │
  └─> UI Steps
```

**Règles :**
- Les couches supérieures peuvent dépendre des couches inférieures
- Les couches inférieures ne peuvent PAS dépendre des couches supérieures
- Les repositories ne doivent PAS dépendre d'autres repositories (même niveau)
- Les repositories dépendent de services (niveau inférieur)

---

## 📂 Structure des fichiers

```
lib/src/
├── welloo_sdk.dart                    # Point d'entrée public
│
├── features/
│   ├── authentication/
│   │   ├── domain/
│   │   │   └── auth_repository.dart
│   │   ├── data/
│   │   │   ├── auth_token_service.dart
│   │   │   ├── client_local_storage_service.dart
│   │   │   └── authentication_remote_data_source.dart
│   │   └── di/
│   │       └── authentication_injection.dart
│   │
│   ├── providers/
│   │   ├── models/
│   │   │   └── provider_metadata.dart
│   │   ├── datasources/
│   │   │   └── providers_remote_data_source.dart
│   │   ├── services/
│   │   │   ├── _provider_service_interface.dart
│   │   │   ├── wave_provider_service.dart
│   │   │   ├── mtn_provider_service.dart
│   │   │   └── wello_provider_service.dart
│   │   └── di/
│   │       └── providers_injection.dart
│   │
│   ├── transactions/
│   │   ├── domain/entities/
│   │   │   ├── transaction_request.dart
│   │   │   ├── transaction_result.dart
│   │   │   └── transaction_type.dart
│   │   ├── views/
│   │   │   ├── transaction_flow.dart
│   │   │   ├── transaction_controller.dart
│   │   │   └── steps/
│   │   │       ├── common/
│   │   │       │   ├── provider_selector_step.dart
│   │   │       │   ├── phone_input_step.dart
│   │   │       │   ├── recipient_input_step.dart
│   │   │       │   └── processing_step.dart
│   │   │       ├── deposit/
│   │   │       │   └── deposit_amount_input_step.dart
│   │   │       └── transfer/
│   │   │           └── transfer_amount_input_step.dart
│   │   └── di/
│   │       └── transactions_injection.dart
│   │
│   └── contacts/
│       ├── domain/entities/
│       │   └── contact.dart
│       ├── domain/repositories/
│       │   └── contacts_repository.dart
│       ├── data/
│       │   └── contacts_data_source.dart
│       ├── views/
│       │   ├── screens/
│       │   │   └── contact_selection_bottomsheet.dart
│       │   └── widgets/
│       │       └── contact_list_item.dart
│       └── di/
│           └── contacts_injection.dart
│
└── shared/
    ├── di/
    │   └── dependencies.dart          # DI principal
    ├── repo/
    │   └── provider_repo.dart         # Shared repository
    ├── network/
    │   └── api_client.dart
    ├── services/
    │   └── connectivity_service.dart
    ├── entities/
    │   ├── client.dart
    │   ├── wallet.dart
    │   └── transaction_flow_data.dart
    ├── errors/
    │   └── user_exceptions.dart
    └── constants/
        └── constants.dart
```

---

## 🎨 Principes architecturaux appliqués

### ✅ **Clean Architecture**
- **Séparation en couches** : Domain, Data, Infrastructure
- **Dépendances unidirectionnelles** : Toujours vers le bas
- **Business logic isolée** : Dans les repositories et entities

### ✅ **SOLID**

#### Single Responsibility Principle (SRP)
- `AuthTokenService` : Gestion des tokens uniquement
- `ClientLocalStorageService` : Gestion des données client uniquement
- `AuthRepository` : Orchestration métier auth uniquement

#### Open/Closed Principle (OCP)
- Extension via nouveaux services providers (`IProviderService`)
- Ajout de nouveaux types de transactions sans modifier l'existant

#### Liskov Substitution Principle (LSP)
- Tous les `IProviderService` sont interchangeables
- Polymorphisme respecté

#### Interface Segregation Principle (ISP)
- Services spécialisés au lieu d'un service monolithique
- Chaque client ne dépend que de ce dont il a besoin

#### Dependency Inversion Principle (DIP)
- Injection de dépendances via GetIt
- Les couches hautes ne dépendent pas des implémentations concrètes

---

### ✅ **DRY (Don't Repeat Yourself)**
- Logique de tokens centralisée dans `AuthTokenService`
- Logique de storage client centralisée dans `ClientLocalStorageService`
- Services réutilisables par plusieurs repositories

---

### ✅ **Separation of Concerns**
- Tokens ≠ Client Data (services séparés)
- Repository ≠ Service (niveaux différents)
- UI ≠ Business Logic (TransactionController sépare les concerns)
- Network ≠ Storage (couches différentes)

---

## 🔧 Dependency Injection

Le SDK utilise **GetIt** pour l'injection de dépendances avec une organisation modulaire par feature.

### Hiérarchie d'initialisation :

```dart
Dependencies.init()
  └─> _initCore()
        ├─ SharedPreferences
        ├─ http.Client
        ├─ Connectivity
        ├─ ConnectivityService
        └─ ApiClient
  └─> _initFeatures()
        ├─ AuthenticationInjection.init()
        ├─ ContactsInjection.init()
        ├─ ProvidersInjection.init()
        └─ TransactionsInjection.init()
```

### Exemple d'injection (Authentication) :

```dart
class AuthenticationInjection {
  static void init(GetIt sl) {
    // Services (bas niveau)
    sl.registerSingleton<AuthTokenService>(
      AuthTokenService(prefs: sl<SharedPreferences>()),
    );

    sl.registerSingleton<ClientLocalStorageService>(
      ClientLocalStorageService(prefs: sl<SharedPreferences>()),
    );

    // Data sources
    sl.registerSingleton<AuthenticationRemoteDataSource>(
      AuthenticationRemoteDataSource(apiClient: sl<ApiClient>()),
    );

    // Repository (haut niveau)
    sl.registerSingleton<AuthRepository>(
      AuthRepository(
        clientStorage: sl<ClientLocalStorageService>(),
        remoteDataSource: sl<AuthenticationRemoteDataSource>(),
        tokenService: sl<AuthTokenService>(),
      ),
    );
  }
}
```

---

## 🚀 Points d'extension

### Ajouter un nouveau provider

1. Créer une classe implémentant `IProviderService`
2. L'enregistrer dans `ProvidersInjection`
3. L'ajouter à `availableImplementations` dans `ProviderRepository`

```dart
class NewProviderService implements IProviderService {
  @override
  ProviderMetadata get metadata => ProviderMetadata(
    code: 'NEW_PROVIDER',
    displayName: 'New Provider',
    // ...
  );

  @override
  Future<TransactionResult> process(TransactionRequest request) async {
    // Implémentation
  }
}
```

### Ajouter un nouveau type de transaction

1. Créer une nouvelle classe `TransactionRequest`
2. Ajouter un enum dans `TransactionType`
3. Créer les steps UI nécessaires
4. Ajouter une méthode `initNewTransaction()` dans `WellooSdk`

---

## 📝 Bonnes pratiques

### ✅ À FAIRE
- Respecter la hiérarchie des couches
- Utiliser l'injection de dépendances
- Séparer les responsabilités
- Logger les actions importantes
- Gérer les erreurs proprement
- Tester avec des mocks

### ❌ À ÉVITER
- Dépendances circulaires
- Repositories qui dépendent d'autres repositories
- Business logic dans l'UI
- Accès direct à SharedPreferences depuis les repositories
- God objects (classes qui font tout)

---

## 🔮 Améliorations futures

### Auto-refresh des tokens JWT
- Implémenter la vérification d'expiration dans `AuthTokenService`
- Ajouter `refreshToken()` dans `AuthenticationRemoteDataSource`
- Automatiser le refresh dans `getValidAccessToken()`

### Cache des providers
- Ajouter un TTL (Time To Live) dans `ProviderRepository`
- Refresh automatique après expiration

### Offline-first
- Queue des transactions offline
- Synchronisation automatique

### Analytics & Monitoring
- Tracking des événements
- Performance monitoring
- Error reporting

---

## 📚 Ressources

- [Clean Architecture (Uncle Bob)](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [SOLID Principles](https://en.wikipedia.org/wiki/SOLID)
- [Flutter Architecture Samples](https://github.com/brianegan/flutter_architecture_samples)
- [GetIt Documentation](https://pub.dev/packages/get_it)

---

**Date de dernière mise à jour** : 2025-01-30
**Version du SDK** : 1.0.0
