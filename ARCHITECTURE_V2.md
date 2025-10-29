# Architecture V2 - Documentation

## 🏗️ Vue d'Ensemble

L'architecture V2 utilise un pattern **MVC (Model-View-Controller)** simplifié et modulaire, optimisé pour gérer:
- ✅ **Plusieurs types d'opérations** (Deposit, Withdraw, Payment, Transfer)
- ✅ **Plusieurs providers** (Wave, MTN, Orange, Moov...)
- ✅ **Capabilities par provider** (Wave: deposit+withdraw, MTN: toutes, etc.)

---

## 📁 Structure du Projet

```
lib/
├── src/
│   ├── core/                           # Cœur du SDK (MVC)
│   │   ├── models/                     # Models
│   │   │   ├── transaction_type.dart   # Enum: deposit, withdraw, payment, transfer
│   │   │   ├── transaction_request.dart # Requests: DepositRequest, WithdrawRequest, etc.
│   │   │   ├── transaction_result.dart  # Results: DepositResult, WithdrawResult, etc.
│   │   │   └── provider_metadata.dart   # Provider info + capabilities
│   │   │
│   │   ├── controllers/                # Controllers
│   │   │   └── transaction_controller.dart # Generic controller pour toutes opérations
│   │   │
│   │   ├── services/                   # Services
│   │   │   ├── provider_service.dart   # Interface + BaseProviderService
│   │   │   └── provider_registry.dart  # Discovery et mapping providers
│   │   │
│   │   └── views/                      # Views
│   │       ├── transaction_flow.dart   # UI générique (Stepper)
│   │       └── steps/
│   │           ├── provider_selector_step.dart
│   │           ├── phone_input_step.dart
│   │           ├── amount_input_step.dart
│   │           └── processing_step.dart
│   │
│   ├── providers/                      # Implémentations providers
│   │   ├── wave/
│   │   │   └── wave_provider_service.dart
│   │   ├── mtn/
│   │   │   └── mtn_provider_service.dart
│   │   └── orange/                     # À ajouter
│   │
│   ├── shared/                         # Utilitaires partagés
│   │   ├── entities/                   # Client, Wallet, Contact
│   │   ├── errors/                     # Error handling
│   │   └── constants/                  # Constantes
│   │
│   ├── infrastructure/                 # Infrastructure
│   │   ├── backend_service.dart        # API backend
│   │   └── dependencies.dart           # Dependency injection
│   │
│   └── welloo_sdk_v2.dart             # Point d'entrée SDK
│
└── welloo_sdk_v2.dart                  # Export public
```

---

## 🎯 Concepts Clés

### 1. Provider Capabilities

Chaque provider déclare ses **capabilities** (types d'opérations supportées):

```dart
ProviderMetadata(
  code: 'OP004',
  displayName: 'Wave',
  capabilities: {
    TransactionType.deposit,    // ✅ Supporte deposit
    TransactionType.withdraw,   // ✅ Supporte withdraw
  },
  ...
)
```

### 2. Provider Registry

Le **ProviderRepository** découvre automatiquement les providers disponibles:

```dart
// Initialisation
await registry.initialize(accessToken: token);

// Récupération providers pour deposit
final providers = registry.getProvidersFor(TransactionType.deposit);
// Retourne: [Wave, MTN, Orange] (tous ceux qui supportent deposit)

// Trouver provider par code
final provider = registry.getProvider('OP004'); // Wave
```

### 3. Generic Transaction Controller

Un **seul controller** gère toutes les opérations:

```dart
final controller = TransactionController(
  registry: ProviderRepository,
  transactionType: TransactionType.deposit,
);

// Load providers
await controller.loadProviders();

// Collect data
controller.selectProvider(provider);
controller.setPhoneNumber('0123456789');
controller.setAmount(10000); // en centimes

// Process
final result = await controller.process(request);
```

### 4. Generic Transaction Flow

Une **seule UI** réutilisée pour toutes les opérations:

```dart
TransactionFlow(
  transactionType: TransactionType.deposit,
  registry: ProviderRepository,
  buildRequest: (data) => DepositRequest(
    providerCode: data.providerCode,
    senderPhoneNumber: data.phoneNumber,
    receiverPhoneNumber: receiverPhone,
    amount: data.amount,
  ),
)
```

---

## 🚀 Utilisation du SDK

### Installation

```yaml
# pubspec.yaml
dependencies:
  welloo_sdk:
    path: ../welloo_sdk
```

### Initialisation

```dart
import 'package:welloo_sdk_v2/welloo_sdk_v2.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SDK
  await WellooSdk.init();

  runApp(MyApp());
}
```

### Exemple: Deposit

```dart
final sdk = WellooSdk();

final result = await sdk.initDeposit(
  context: context,
  receiverPhoneNumber: '0564256864',
  accessToken: userToken, // optionnel
);

// Handle result
switch (result.status) {
  case TransactionStatus.succeeded:
    print('Deposit successful: ${result.transactionId}');

    // Provider-specific handling
    if (result is WaveDepositResult) {
      // Launch Wave URL
      launchUrl(Uri.parse(result.launchUrl));
    } else if (result is MtnDepositResult) {
      // Show MTN USSD code
      showDialog(..., child: Text('Dial: ${result.ussdCode}'));
    }
    break;

  case TransactionStatus.failed:
    print('Error: ${result.errorMessage}');
    break;

  case TransactionStatus.canceled:
    print('User canceled');
    break;
}
```

### Exemple: Withdraw

```dart
final result = await sdk.initWithdraw(
  context: context,
  senderPhoneNumber: walletPhone,
  accessToken: userToken,
);
```

### Exemple: Payment

```dart
final result = await sdk.initPayment(
  context: context,
  merchantId: 'MERCHANT_123',
  accessToken: userToken,
);
```

### Exemple: Transfer

```dart
final result = await sdk.initTransfer(
  context: context,
  senderPhoneNumber: userPhone,
  accessToken: userToken,
);
```

---

## 🔧 Ajouter un Nouveau Provider

### Étape 1: Créer le Provider Service

```dart
// lib/src/providers/orange/orange_provider_service.dart
import 'package:http/http.dart' as http;
import 'package:welloo_sdk/src/core/models/provider_metadata.dart';
import 'package:welloo_sdk/src/core/models/transaction_request.dart';
import 'package:welloo_sdk/src/core/models/transaction_result.dart';
import 'package:welloo_sdk/src/core/models/transaction_type.dart';
import 'package:welloo_sdk/src/core/services/provider_service.dart';

class OrangeProviderService extends BaseProviderService {
  final http.Client _httpClient;

  OrangeProviderService({required http.Client httpClient})
      : _httpClient = httpClient,
        super(
          ProviderMetadata(
            code: 'OP003',
            displayName: 'Orange Money',
            logoUrl: '',
            capabilities: {
              TransactionType.deposit,
              TransactionType.payment,
            },
            fees: 0.0,
            commission: 0.0,
            usePercentageForCommission: false,
            isAvailable: true,
          ),
        );

  @override
  Future<DepositResult> processDeposit(DepositRequest request) async {
    // Implement Orange deposit logic
    final response = await _httpClient.post(...);

    return OrangeDepositResult(
      transactionId: response['id'],
      status: TransactionStatus.inProgress,
      paymentToken: response['token'],
      timestamp: DateTime.now(),
    );
  }

  @override
  Future<PaymentResult> processPayment(PaymentRequest request) async {
    // Implement Orange payment logic
  }
}
```

### Étape 2: Enregistrer dans Dependencies

```dart
// lib/src/infrastructure/dependencies.dart
..registerSingleton<ProviderRepository>(
  ProviderRepository(
    backendService: sl<BackendService>(),
    availableImplementations: [
      WaveProviderService(httpClient: httpClient),
      MtnProviderService(httpClient: httpClient),
      OrangeProviderService(httpClient: httpClient), // ✅ Ajouté!
    ],
  ),
)
```

**C'est tout!** Le provider est automatiquement découvert et disponible.

---

## 📊 Comparaison: V1 vs V2

| Aspect | V1 (BLoC) | V2 (MVC) |
|--------|-----------|----------|
| **Architecture** | BLoC + Repository + Factory | Controller + Registry |
| **Fichiers par opération** | ~15 fichiers | ~3 fichiers réutilisés |
| **Lignes de code** | ~2000 | ~800 |
| **Ajout provider** | 5+ fichiers modifiés | 1 fichier créé |
| **Ajout opération** | Dupliquer structure | Réutiliser flow |
| **State management** | Cubit + Either + Repo | ChangeNotifier |
| **Navigation** | PageController custom | Stepper natif |
| **Complexité** | Élevée | Faible |
| **SOLID** | Partiellement | Totalement |
| **DRY** | Violations | Respecté |

---

## ✅ Principes Respectés

### SOLID

| Principe | Application |
|----------|-------------|
| **S**ingle Responsibility | TransactionController = state, ProviderService = logic métier |
| **O**pen/Closed | Ajouter provider sans modifier code existant |
| **L**iskov Substitution | Tous providers implémentent BaseProviderService |
| **I**nterface Segregation | Interfaces spécifiques par opération |
| **D**ependency Inversion | Controller dépend de ProviderRepository abstrait |

### DRY (Don't Repeat Yourself)

- ✅ **Un seul controller** pour toutes opérations
- ✅ **Un seul flow UI** réutilisé
- ✅ **Steps réutilisables** entre opérations
- ✅ **BaseProviderService** pour logique commune

---

## 🧪 Tests

```dart
// test/provider_registry_test.dart
void main() {
  group('ProviderRepository', () {
    test('should return providers for deposit', () async {
      final registry = ProviderRepository(
        backendService: mockBackend,
        availableImplementations: [
          WaveProviderService(httpClient: mockClient),
          MtnProviderService(httpClient: mockClient),
        ],
      );

      await registry.initialize();

      final providers = registry.getProvidersFor(TransactionType.deposit);

      expect(providers, hasLength(2));
      expect(providers[0].displayName, 'Wave');
    });
  });
}
```

---

## 📝 TODO

- [ ] Ajouter Orange Money provider
- [ ] Ajouter Moov Money provider
- [ ] Ajouter tests unitaires
- [ ] Ajouter tests d'intégration
- [ ] Supprimer anciens fichiers BLoC (v1)
- [ ] Documentation API complète
- [ ] Exemples d'utilisation avancés

---

## 🎯 Migration V1 → V2

### Avant (V1)
```dart
import 'package:welloo_sdk/welloo_sdk.dart';

await WellooSdk.init();
final sdk = WellooSdk();
final result = await sdk.initDeposit(context: context);
```

### Après (V2)
```dart
import 'package:welloo_sdk_v2/welloo_sdk_v2.dart';

await WellooSdk.init();
final sdk = WellooSdk();
final result = await sdk.initDeposit(
  context: context,
  receiverPhoneNumber: walletPhone,
);
```

**Changements:**
- Import: `welloo_sdk` → `welloo_sdk_v2`
- Classe: `WellooSdk` → `WellooSdk`
- Paramètre obligatoire: `receiverPhoneNumber` ajouté

---

Généré avec ❤️ par Claude Code
