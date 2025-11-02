# Structure Réaliste Basée sur le Code Existant - Welloo SDK

## 📂 Arborescence Complète (Basée sur l'Existant)

```
lib/
├── welloo_sdk.dart
│
└── src/
    ├── welloo_sdk.dart
    │
    ├── features/
    │   │
    │   ├── authentication/
    │   │   ├── presentation/
    │   │   │   └── cubit/
    │   │   │       ├── auth_cubit.dart
    │   │   │       └── auth_state.dart
    │   │   │
    │   │   ├── domain/
    │   │   │   ├── usecases/
    │   │   │   │   ├── register_client_usecase.dart
    │   │   │   │   ├── logout_usecase.dart
    │   │   │   │   ├── get_current_client_usecase.dart
    │   │   │   │   └── check_user_registered_usecase.dart
    │   │   │   └── repositories/
    │   │   │       └── auth_repository.dart
    │   │   │
    │   │   ├── data/
    │   │   │   ├── repositories/
    │   │   │   │   └── auth_repository_impl.dart
    │   │   │   ├── datasources/
    │   │   │   │   ├── i_authentication_datasource.dart
    │   │   │   │   ├── authentication_remote_datasource.dart
    │   │   │   │   └── mock_authentication_datasource.dart
    │   │   │   ├── models/
    │   │   │   │   └── client_model.dart
    │   │   │   └── services/
    │   │   │       ├── i_auth_token_service.dart
    │   │   │       ├── auth_token_service.dart
    │   │   │       ├── i_client_local_storage_service.dart
    │   │   │       └── client_local_storage_service.dart
    │   │   │
    │   │   └── di/
    │   │       └── authentication_injection.dart
    │   │
    │   ├── wallet/
    │   │   ├── presentation/
    │   │   │   └── cubit/
    │   │   │       ├── wallet_cubit.dart
    │   │   │       └── wallet_state.dart
    │   │   │
    │   │   ├── domain/
    │   │   │   ├── usecases/
    │   │   │   │   ├── get_wallet_balance_usecase.dart
    │   │   │   │   └── refresh_wallet_usecase.dart
    │   │   │   └── repositories/
    │   │   │       └── wallet_repository.dart
    │   │   │
    │   │   ├── data/
    │   │   │   ├── repositories/
    │   │   │   │   └── wallet_repository_impl.dart
    │   │   │   ├── datasources/
    │   │   │   │   ├── i_wallet_datasource.dart
    │   │   │   │   ├── wallet_remote_datasource.dart
    │   │   │   │   └── mock_wallet_datasource.dart
    │   │   │   └── models/
    │   │   │       └── wallet_model.dart
    │   │   │
    │   │   └── di/
    │   │       └── wallet_injection.dart
    │   │
    │   ├── contacts/
    │   │   ├── presentation/
    │   │   │   ├── cubit/
    │   │   │   │   ├── contact_cubit.dart
    │   │   │   │   └── contact_state.dart
    │   │   │   ├── screens/
    │   │   │   │   └── contact_selection_bottomsheet.dart
    │   │   │   └── widgets/
    │   │   │       ├── contact_selector_button.dart
    │   │   │       ├── contact_list_item.dart
    │   │   │       └── contact_search_bar.dart
    │   │   │
    │   │   ├── domain/
    │   │   │   ├── entities/
    │   │   │   │   ├── contact.dart
    │   │   │   │   └── phone_criteria.dart
    │   │   │   ├── usecases/
    │   │   │   │   ├── get_contacts_usecase.dart
    │   │   │   │   └── search_contacts_usecase.dart
    │   │   │   └── repositories/
    │   │   │       └── contact_repository.dart
    │   │   │
    │   │   ├── data/
    │   │   │   ├── repositories/
    │   │   │   │   └── contact_repository_impl.dart
    │   │   │   ├── datasources/
    │   │   │   │   ├── i_contact_local_datasource.dart
    │   │   │   │   ├── contact_local_datasource.dart
    │   │   │   │   ├── i_contact_remote_datasource.dart
    │   │   │   │   ├── contact_remote_datasource.dart
    │   │   │   │   └── mock_contact_datasource.dart
    │   │   │   └── models/
    │   │   │       └── contact_model.dart
    │   │   │
    │   │   └── di/
    │   │       └── contacts_injection.dart
    │   │
    │   ├── transactions/
    │   │   ├── presentation/
    │   │   │   ├── cubit/
    │   │   │   │   ├── transaction_cubit.dart
    │   │   │   │   ├── transaction_state.dart
    │   │   │   │   ├── deposit_cubit.dart
    │   │   │   │   ├── deposit_state.dart
    │   │   │   │   ├── multi_transfer_cubit.dart
    │   │   │   │   └── multi_transfer_state.dart
    │   │   │   ├── screens/
    │   │   │   │   └── transaction_flow.dart
    │   │   │   └── widgets/
    │   │   │       └── steps/
    │   │   │           ├── common/
    │   │   │           │   ├── provider_selector_step.dart
    │   │   │           │   ├── phone_input_step.dart
    │   │   │           │   ├── processing_step.dart
    │   │   │           │   └── summary_step.dart
    │   │   │           ├── deposit/
    │   │   │           │   └── deposit_amount_input_step.dart
    │   │   │           └── transfer/
    │   │   │               ├── recipient_input_step.dart
    │   │   │               ├── transfer_amount_input_step.dart
    │   │   │               └── multi_transfer_processing_step.dart
    │   │   │
    │   │   ├── domain/
    │   │   │   ├── entities/
    │   │   │   │   ├── transaction_type.dart
    │   │   │   │   ├── transaction_request.dart
    │   │   │   │   ├── deposit_request.dart
    │   │   │   │   ├── transfer_request.dart
    │   │   │   │   ├── payment_request.dart
    │   │   │   │   ├── transaction_result.dart
    │   │   │   │   ├── transfer_recipient.dart
    │   │   │   │   └── multi_transfer_result.dart
    │   │   │   ├── usecases/
    │   │   │   │   ├── process_deposit_usecase.dart
    │   │   │   │   ├── process_transfer_usecase.dart
    │   │   │   │   ├── process_payment_usecase.dart
    │   │   │   │   └── process_wave_deposit_usecase.dart
    │   │   │   └── repositories/
    │   │   │       └── transaction_repository.dart
    │   │   │
    │   │   ├── data/
    │   │   │   └── repositories/
    │   │   │       └── transaction_repository_impl.dart
    │   │   │
    │   │   └── di/
    │   │       └── transactions_injection.dart
    │   │
    │   └── providers/
    │       ├── data/
    │       │   ├── services/
    │       │   │   ├── _provider_service_interface.dart
    │       │   │   ├── wave_provider_service.dart
    │       │   │   ├── wello_provider_service.dart
    │       │   │   ├── mtn_provider_service.dart
    │       │   │   ├── orange_provider_service.dart
    │       │   │   └── moov_provider_service.dart
    │       │   ├── datasources/
    │       │   │   ├── i_providers_datasource.dart
    │       │   │   ├── providers_remote_datasource.dart
    │       │   │   └── mock_providers_datasource.dart
    │       │   └── models/
    │       │       └── provider_metadata.dart
    │       │
    │       └── di/
    │           └── providers_injection.dart
    │
    └── shared/
        ├── entities/
        │   ├── client.dart
        │   ├── wallet.dart
        │   ├── result.dart
        │   └── transaction_flow_data.dart
        │
        ├── widgets/
        │   ├── amount_input.dart
        │   ├── phone_input.dart
        │   └── currency_text.dart
        │
        ├── constants/
        │   ├── constants.dart
        │   └── transaction_limits.dart
        │
        ├── extensions/
        │   └── formatting_extensions.dart
        │
        ├── config/
        │   └── sdk_config.dart
        │
        ├── network/
        │   ├── api_client.dart
        │   ├── authenticated_api_client.dart
        │   ├── mock_api_client.dart
        │   ├── mock_api_client_adapter.dart
        │   ├── api_response.dart
        │   ├── http_error_mapper.dart
        │   └── network_info.dart
        │
        ├── errors/
        │   ├── app_exceptions.dart
        │   └── app_failures.dart
        │
        ├── typedefs/
        │   └── result_types.dart
        │
        ├── repository/
        │   └── base_repository_mixin.dart
        │
        ├── services/
        │   └── idempotency_service.dart
        │
        ├── data/
        │   ├── i_auth_token_service.dart
        │   └── i_client_local_storage_service.dart
        │
        ├── cubit/
        │   └── app_cubit_observer.dart
        │
        ├── repo/
        │   └── provider_repo.dart
        │
        └── di/
            └── dependencies.dart
```

---

## 📊 Statistiques Réalistes par Feature

### 🔐 Authentication (15 fichiers)

**Presentation (2 fichiers)** - PAS de screens/widgets
```
authentication/presentation/cubit/
├── auth_cubit.dart
└── auth_state.dart
```

**Domain (5 fichiers)**
```
authentication/domain/
├── usecases/
│   ├── register_client_usecase.dart
│   ├── logout_usecase.dart
│   ├── get_current_client_usecase.dart
│   └── check_user_registered_usecase.dart
└── repositories/
    └── auth_repository.dart
```

**Data (7 fichiers)**
```
authentication/data/
├── repositories/
│   └── auth_repository_impl.dart
├── datasources/
│   ├── i_authentication_datasource.dart
│   ├── authentication_remote_datasource.dart
│   └── mock_authentication_datasource.dart
├── models/
│   └── client_model.dart
└── services/
    ├── i_auth_token_service.dart
    ├── auth_token_service.dart
    ├── i_client_local_storage_service.dart
    └── client_local_storage_service.dart
```

**DI (1 fichier)**
```
authentication/di/
└── authentication_injection.dart
```

---

### 💰 Wallet (9 fichiers)

**Presentation (2 fichiers)** - PAS de screens/widgets
```
wallet/presentation/cubit/
├── wallet_cubit.dart
└── wallet_state.dart
```

**Domain (3 fichiers)**
```
wallet/domain/
├── usecases/
│   ├── get_wallet_balance_usecase.dart
│   └── refresh_wallet_usecase.dart
└── repositories/
    └── wallet_repository.dart
```

**Data (4 fichiers)**
```
wallet/data/
├── repositories/
│   └── wallet_repository_impl.dart
├── datasources/
│   ├── i_wallet_datasource.dart
│   ├── wallet_remote_datasource.dart
│   └── mock_wallet_datasource.dart
└── models/
    └── wallet_model.dart
```

**DI (1 fichier)**
```
wallet/di/
└── wallet_injection.dart
```

---

### 📞 Contacts (16 fichiers)

**Presentation (6 fichiers)** - Avec UI existante
```
contacts/presentation/
├── cubit/
│   ├── contact_cubit.dart
│   └── contact_state.dart
├── screens/
│   └── contact_selection_bottomsheet.dart    ✅ EXISTE
└── widgets/
    ├── contact_selector_button.dart           ✅ EXISTE
    ├── contact_list_item.dart                 ✅ EXISTE
    └── contact_search_bar.dart                ✅ EXISTE
```

**Domain (5 fichiers)**
```
contacts/domain/
├── entities/
│   ├── contact.dart
│   └── phone_criteria.dart
├── usecases/
│   ├── get_contacts_usecase.dart
│   └── search_contacts_usecase.dart
└── repositories/
    └── contact_repository.dart
```

**Data (6 fichiers)**
```
contacts/data/
├── repositories/
│   └── contact_repository_impl.dart
├── datasources/
│   ├── i_contact_local_datasource.dart
│   ├── contact_local_datasource.dart
│   ├── i_contact_remote_datasource.dart
│   ├── contact_remote_datasource.dart
│   └── mock_contact_datasource.dart
└── models/
    └── contact_model.dart
```

**DI (1 fichier)**
```
contacts/di/
└── contacts_injection.dart
```

---

### 💳 Transactions (30 fichiers)

**Presentation (16 fichiers)** - Avec UI existante
```
transactions/presentation/
├── cubit/
│   ├── transaction_cubit.dart
│   ├── transaction_state.dart
│   ├── deposit_cubit.dart
│   ├── deposit_state.dart
│   ├── multi_transfer_cubit.dart
│   └── multi_transfer_state.dart
├── screens/
│   └── transaction_flow.dart                  ✅ EXISTE
└── widgets/steps/
    ├── common/
    │   ├── provider_selector_step.dart        ✅ EXISTE
    │   ├── phone_input_step.dart              ✅ EXISTE
    │   ├── processing_step.dart               ✅ EXISTE
    │   └── summary_step.dart                  ✅ EXISTE
    ├── deposit/
    │   └── deposit_amount_input_step.dart     ✅ EXISTE
    └── transfer/
        ├── recipient_input_step.dart          ✅ EXISTE
        ├── transfer_amount_input_step.dart    ✅ EXISTE
        └── multi_transfer_processing_step.dart ✅ EXISTE
```

**Domain (13 fichiers)**
```
transactions/domain/
├── entities/
│   ├── transaction_type.dart
│   ├── transaction_request.dart
│   ├── deposit_request.dart
│   ├── transfer_request.dart
│   ├── payment_request.dart
│   ├── transaction_result.dart
│   ├── transfer_recipient.dart
│   └── multi_transfer_result.dart
├── usecases/
│   ├── process_deposit_usecase.dart
│   ├── process_transfer_usecase.dart
│   ├── process_payment_usecase.dart
│   └── process_wave_deposit_usecase.dart
└── repositories/
    └── transaction_repository.dart
```

**Data (1 fichier)**
```
transactions/data/repositories/
└── transaction_repository_impl.dart
```

**DI (1 fichier)**
```
transactions/di/
└── transactions_injection.dart
```

---

### 🏪 Providers (10 fichiers)

**Pas de Presentation** - Service-based architecture
```
providers/data/
├── services/
│   ├── _provider_service_interface.dart
│   ├── wave_provider_service.dart
│   ├── wello_provider_service.dart
│   ├── mtn_provider_service.dart
│   ├── orange_provider_service.dart
│   └── moov_provider_service.dart
├── datasources/
│   ├── i_providers_datasource.dart
│   ├── providers_remote_datasource.dart
│   └── mock_providers_datasource.dart
└── models/
    └── provider_metadata.dart

providers/di/
└── providers_injection.dart
```

---

### 🔧 Shared (27 fichiers)

**Entities (4 fichiers)**
```
shared/entities/
├── client.dart
├── wallet.dart
├── result.dart
└── transaction_flow_data.dart
```

**Widgets (3 fichiers)** - Widgets globaux existants
```
shared/widgets/
├── amount_input.dart           ✅ EXISTE
├── phone_input.dart            ✅ EXISTE
└── currency_text.dart          ✅ EXISTE
```

**Constants (2 fichiers)**
```
shared/constants/
├── constants.dart
└── transaction_limits.dart
```

**Extensions (1 fichier)**
```
shared/extensions/
└── formatting_extensions.dart
```

**Config (1 fichier)**
```
shared/config/
└── sdk_config.dart
```

**Network (7 fichiers)**
```
shared/network/
├── api_client.dart
├── authenticated_api_client.dart
├── mock_api_client.dart
├── mock_api_client_adapter.dart
├── api_response.dart
├── http_error_mapper.dart
└── network_info.dart
```

**Errors (2 fichiers)**
```
shared/errors/
├── app_exceptions.dart
└── app_failures.dart
```

**Typedefs (1 fichier)**
```
shared/typedefs/
└── result_types.dart
```

**Repository (1 fichier)**
```
shared/repository/
└── base_repository_mixin.dart
```

**Services (1 fichier)**
```
shared/services/
└── idempotency_service.dart
```

**Data (2 fichiers)**
```
shared/data/
├── i_auth_token_service.dart
└── i_client_local_storage_service.dart
```

**Cubit (1 fichier)**
```
shared/cubit/
└── app_cubit_observer.dart
```

**Repo (1 fichier)**
```
shared/repo/
└── provider_repo.dart
```

**DI (1 fichier)**
```
shared/di/
└── dependencies.dart
```

---

## 📈 Tableau Récapitulatif Réaliste

| Feature | Presentation | Domain | Data | DI | **Total** | UI Existante |
|---------|--------------|--------|------|----|----|--------------|
| **Authentication** | 2 (cubit seulement) | 5 | 7 | 1 | **15** | ❌ Non |
| **Wallet** | 2 (cubit seulement) | 3 | 4 | 1 | **10** | ❌ Non |
| **Contacts** | 6 (cubit + UI) | 5 | 6 | 1 | **18** | ✅ Oui (1 screen + 3 widgets) |
| **Transactions** | 16 (cubit + UI) | 13 | 1 | 1 | **31** | ✅ Oui (1 screen + 8 steps) |
| **Providers** | 0 | 0 | 9 | 1 | **10** | ❌ Non (service-based) |
| **Shared** | 4 | 4 | 18 | 1 | **27** | ✅ Oui (3 widgets globaux) |
| **SDK Core** | - | - | - | - | **2** | - |

**Total : ~113 fichiers**

---

## 🎯 UI Existante - Inventaire Complet

### Contacts Feature
```
✅ 1 Screen:
   - contact_selection_bottomsheet.dart

✅ 3 Widgets:
   - contact_selector_button.dart
   - contact_list_item.dart
   - contact_search_bar.dart
```

### Transactions Feature
```
✅ 1 Screen:
   - transaction_flow.dart

✅ 8 Step Widgets:
   Common (4):
   - provider_selector_step.dart
   - phone_input_step.dart
   - processing_step.dart
   - summary_step.dart

   Deposit (1):
   - deposit_amount_input_step.dart

   Transfer (3):
   - recipient_input_step.dart
   - transfer_amount_input_step.dart
   - multi_transfer_processing_step.dart
```

### Shared Widgets
```
✅ 3 Global Widgets:
   - amount_input.dart
   - phone_input.dart
   - currency_text.dart
```

**Total UI Existante : 15 composants**
- 2 Screens
- 11 Feature Widgets
- 3 Shared Widgets

---

## 🔄 Fichiers à Créer pour Migration Complète

### Authentication (À créer)
```
✅ À créer:
   - auth_cubit.dart
   - auth_state.dart
   - register_client_usecase.dart
   - logout_usecase.dart
   - get_current_client_usecase.dart
   - check_user_registered_usecase.dart
   - auth_repository.dart (interface abstract)
   - auth_repository_impl.dart (renommer l'actuel)
```

### Wallet (À créer)
```
✅ À créer:
   - wallet_cubit.dart
   - wallet_state.dart
   - get_wallet_balance_usecase.dart
   - refresh_wallet_usecase.dart
   - wallet_repository.dart (interface abstract)
   - wallet_repository_impl.dart (renommer l'actuel)
```

### Contacts (À créer)
```
✅ À créer:
   - contact_cubit.dart
   - contact_state.dart
   - i_contact_local_datasource.dart
   - i_contact_remote_datasource.dart
   - mock_contact_datasource.dart
```

### Transactions (À créer)
```
✅ À créer:
   - transaction_cubit.dart
   - transaction_state.dart
   - deposit_cubit.dart
   - deposit_state.dart
   - multi_transfer_cubit.dart
   - multi_transfer_state.dart
   - process_deposit_usecase.dart
   - process_transfer_usecase.dart
   - process_payment_usecase.dart
   - transaction_repository.dart
   - transaction_repository_impl.dart
```

### Shared (À créer)
```
✅ À créer:
   - app_cubit_observer.dart
```

---

## 📋 Plan de Migration Réaliste

### Phase 1: Wallet (Simple - 8 nouveaux fichiers)
- [x] Créer wallet_cubit.dart
- [x] Créer wallet_state.dart
- [x] Créer get_wallet_balance_usecase.dart
- [x] Créer refresh_wallet_usecase.dart
- [x] Créer wallet_repository.dart (abstract)
- [x] Renommer en wallet_repository_impl.dart
- [x] Créer app_cubit_observer.dart (shared)
- [x] Mettre à jour wallet_injection.dart

### Phase 2: Authentication (8 nouveaux fichiers)
- [x] Créer auth_cubit.dart
- [x] Créer auth_state.dart
- [x] Créer les 4 usecases
- [x] Créer auth_repository.dart (abstract)
- [x] Renommer en auth_repository_impl.dart
- [x] Mettre à jour authentication_injection.dart

### Phase 3: Contacts (5 nouveaux fichiers)
- [x] Créer contact_cubit.dart
- [x] Créer contact_state.dart
- [x] Créer les 3 interfaces datasources
- [x] Mettre à jour contacts_injection.dart
- [x] Migrer les widgets existants

### Phase 4: Transactions (13 nouveaux fichiers)
- [x] Créer les 3 cubits + states
- [x] Créer les 4 usecases
- [x] Créer transaction_repository + impl
- [x] Mettre à jour transactions_injection.dart
- [x] Migrer transaction_flow.dart et les steps

---

## Résumé

**Fichiers Existants : ~113**
**Fichiers à Créer : ~34**
**Total Final : ~147 fichiers**

**UI Existante à Préserver :**
- ✅ 2 Screens (Contacts, Transactions)
- ✅ 11 Feature Widgets
- ✅ 3 Shared Widgets

**Pas de création de screens inutiles - Focus sur l'architecture backend (Cubits, UseCases, Repositories) !**
