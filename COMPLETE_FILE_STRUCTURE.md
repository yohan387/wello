# Structure Complète avec Noms de Fichiers - Welloo SDK

## 📂 Arborescence Complète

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
    │   │   │   ├── cubit/
    │   │   │   │   ├── auth_cubit.dart
    │   │   │   │   └── auth_state.dart
    │   │   │   ├── screens/
    │   │   │   │   ├── login_screen.dart (optionnel)
    │   │   │   │   └── register_screen.dart (optionnel)
    │   │   │   └── widgets/
    │   │   │       ├── auth_status_widget.dart
    │   │   │       └── login_form_widget.dart (optionnel)
    │   │   │
    │   │   ├── domain/
    │   │   │   ├── entities/
    │   │   │   │   └── (partagé avec shared/entities/client.dart)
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
    │   │   │   ├── cubit/
    │   │   │   │   ├── wallet_cubit.dart
    │   │   │   │   └── wallet_state.dart
    │   │   │   ├── screens/
    │   │   │   │   ├── wallet_screen.dart
    │   │   │   │   └── wallet_history_screen.dart (optionnel/futur)
    │   │   │   └── widgets/
    │   │   │       ├── wallet_balance_card.dart
    │   │   │       ├── wallet_info_widget.dart
    │   │   │       └── wallet_refresh_button.dart
    │   │   │
    │   │   ├── domain/
    │   │   │   ├── entities/
    │   │   │   │   └── (partagé avec shared/entities/wallet.dart)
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
    │   │   │       ├── contact_search_bar.dart
    │   │   │       └── contact_avatar.dart
    │   │   │
    │   │   ├── domain/
    │   │   │   ├── entities/
    │   │   │   │   ├── contact.dart
    │   │   │   │   └── phone_criteria.dart
    │   │   │   ├── usecases/
    │   │   │   │   ├── get_contacts_usecase.dart
    │   │   │   │   ├── search_contacts_usecase.dart
    │   │   │   │   └── request_permission_usecase.dart (optionnel)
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

## 📊 Détail par Feature avec Comptage

### 🔐 Authentication (15 fichiers)

**Presentation (5 fichiers)**
```
authentication/presentation/
├── cubit/
│   ├── auth_cubit.dart
│   └── auth_state.dart
├── screens/
│   ├── login_screen.dart (optionnel)
│   └── register_screen.dart (optionnel)
└── widgets/
    ├── auth_status_widget.dart
    └── login_form_widget.dart (optionnel)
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

**Data (8 fichiers)**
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

### 💰 Wallet (12 fichiers)

**Presentation (5 fichiers)**
```
wallet/presentation/
├── cubit/
│   ├── wallet_cubit.dart
│   └── wallet_state.dart
├── screens/
│   ├── wallet_screen.dart
│   └── wallet_history_screen.dart (optionnel)
└── widgets/
    ├── wallet_balance_card.dart
    ├── wallet_info_widget.dart
    └── wallet_refresh_button.dart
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

**Presentation (6 fichiers)**
```
contacts/presentation/
├── cubit/
│   ├── contact_cubit.dart
│   └── contact_state.dart
├── screens/
│   └── contact_selection_bottomsheet.dart
└── widgets/
    ├── contact_selector_button.dart
    ├── contact_list_item.dart
    ├── contact_search_bar.dart
    └── contact_avatar.dart
```

**Domain (5 fichiers)**
```
contacts/domain/
├── entities/
│   ├── contact.dart
│   └── phone_criteria.dart
├── usecases/
│   ├── get_contacts_usecase.dart
│   ├── search_contacts_usecase.dart
│   └── request_permission_usecase.dart (optionnel)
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

### 💳 Transactions (22 fichiers)

**Presentation (16 fichiers)**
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
│   └── transaction_flow.dart
└── widgets/
    └── steps/
        ├── common/
        │   ├── provider_selector_step.dart
        │   ├── phone_input_step.dart
        │   ├── processing_step.dart
        │   └── summary_step.dart
        ├── deposit/
        │   └── deposit_amount_input_step.dart
        └── transfer/
            ├── recipient_input_step.dart
            ├── transfer_amount_input_step.dart
            └── multi_transfer_processing_step.dart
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
transactions/data/
└── repositories/
    └── transaction_repository_impl.dart
```

**DI (1 fichier)**
```
transactions/di/
└── transactions_injection.dart
```

---

### 🏪 Providers (10 fichiers)

**Data (9 fichiers)**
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
```

**DI (1 fichier)**
```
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

**Widgets (3 fichiers)**
```
shared/widgets/
├── amount_input.dart
├── phone_input.dart
└── currency_text.dart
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

## 📈 Statistiques Globales

| Feature | Presentation | Domain | Data | DI | **Total** |
|---------|--------------|--------|------|----|----|
| **Authentication** | 5 | 5 | 8 | 1 | **19** |
| **Wallet** | 5 | 3 | 4 | 1 | **13** |
| **Contacts** | 6 | 5 | 6 | 1 | **18** |
| **Transactions** | 16 | 13 | 1 | 1 | **31** |
| **Providers** | 0 | 0 | 9 | 1 | **10** |
| **Shared** | 7 | 4 | 15 | 1 | **27** |
| **SDK Core** | - | - | - | - | **2** |

**Total général : ~120 fichiers**

---

## 🎯 Fichiers SDK Core

```
lib/
├── welloo_sdk.dart                    # Export principal
└── src/
    └── welloo_sdk.dart                # Classe WellooSdk
```

---

## 📱 Example App

```
example/
├── lib/
│   ├── main.dart
│   ├── screens/
│   │   ├── home_screen.dart
│   │   ├── demo_deposit_screen.dart
│   │   ├── demo_transfer_screen.dart
│   │   └── demo_payment_screen.dart
│   └── widgets/
│       └── demo_button.dart
├── android/
├── ios/
└── pubspec.yaml
```

---

## 📋 Liste Alphanumérique Complète

### A
```
amount_input.dart
api_client.dart
api_response.dart
app_cubit_observer.dart
app_exceptions.dart
app_failures.dart
auth_cubit.dart
auth_repository.dart
auth_repository_impl.dart
auth_state.dart
auth_status_widget.dart
auth_token_service.dart
authentication_injection.dart
authentication_remote_datasource.dart
```

### B
```
base_repository_mixin.dart
```

### C
```
check_user_registered_usecase.dart
client.dart
client_local_storage_service.dart
client_model.dart
constants.dart
contact.dart
contact_avatar.dart
contact_cubit.dart
contact_list_item.dart
contact_local_datasource.dart
contact_model.dart
contact_remote_datasource.dart
contact_repository.dart
contact_repository_impl.dart
contact_search_bar.dart
contact_selection_bottomsheet.dart
contact_selector_button.dart
contact_state.dart
contacts_injection.dart
currency_text.dart
```

### D
```
dependencies.dart
deposit_amount_input_step.dart
deposit_cubit.dart
deposit_request.dart
deposit_state.dart
```

### F
```
formatting_extensions.dart
```

### G
```
get_contacts_usecase.dart
get_current_client_usecase.dart
get_wallet_balance_usecase.dart
```

### H
```
http_error_mapper.dart
```

### I
```
i_auth_token_service.dart
i_authentication_datasource.dart
i_client_local_storage_service.dart
i_contact_local_datasource.dart
i_contact_remote_datasource.dart
i_providers_datasource.dart
i_wallet_datasource.dart
idempotency_service.dart
```

### L
```
login_form_widget.dart (optionnel)
login_screen.dart (optionnel)
logout_usecase.dart
```

### M
```
mock_api_client.dart
mock_api_client_adapter.dart
mock_authentication_datasource.dart
mock_contact_datasource.dart
mock_providers_datasource.dart
mock_wallet_datasource.dart
moov_provider_service.dart
mtn_provider_service.dart
multi_transfer_cubit.dart
multi_transfer_processing_step.dart
multi_transfer_result.dart
multi_transfer_state.dart
```

### N
```
network_info.dart
```

### O
```
orange_provider_service.dart
```

### P
```
payment_request.dart
phone_criteria.dart
phone_input.dart
phone_input_step.dart
process_deposit_usecase.dart
process_payment_usecase.dart
process_transfer_usecase.dart
process_wave_deposit_usecase.dart
processing_step.dart
provider_metadata.dart
provider_repo.dart
provider_selector_step.dart
providers_injection.dart
providers_remote_datasource.dart
```

### R
```
recipient_input_step.dart
refresh_wallet_usecase.dart
register_client_usecase.dart
register_screen.dart (optionnel)
request_permission_usecase.dart (optionnel)
result.dart
result_types.dart
```

### S
```
sdk_config.dart
search_contacts_usecase.dart
summary_step.dart
```

### T
```
transaction_cubit.dart
transaction_flow.dart
transaction_flow_data.dart
transaction_limits.dart
transaction_repository.dart
transaction_repository_impl.dart
transaction_request.dart
transaction_result.dart
transaction_state.dart
transaction_type.dart
transactions_injection.dart
transfer_amount_input_step.dart
transfer_recipient.dart
transfer_request.dart
```

### W
```
wallet.dart
wallet_balance_card.dart
wallet_cubit.dart
wallet_history_screen.dart (optionnel)
wallet_info_widget.dart
wallet_injection.dart
wallet_model.dart
wallet_refresh_button.dart
wallet_remote_datasource.dart
wallet_repository.dart
wallet_repository_impl.dart
wallet_screen.dart
wallet_state.dart
wave_provider_service.dart
wello_provider_service.dart
welloo_sdk.dart (x2 - lib/ et src/)
```

### _
```
_provider_service_interface.dart
```

---

## 🔢 Récapitulatif Final

**Total de fichiers par catégorie :**
- **Cubit/State** : 12 fichiers (6 features × 2)
- **Screens** : 10 fichiers
- **Widgets** : 20 fichiers
- **Entities** : 15 fichiers
- **UseCases** : 13 fichiers
- **Repositories** : 11 fichiers (interfaces + impl)
- **DataSources** : 16 fichiers (interfaces + impl + mock)
- **Models** : 5 fichiers
- **Services** : 8 fichiers
- **DI** : 7 fichiers
- **Network/Errors/Config/Extensions** : 15 fichiers
- **Core** : 2 fichiers

**TOTAL : ~120 fichiers Dart dans le SDK**

---

## 🎯 Prochaine Étape

Utiliser cette structure pour :
1. ✅ Créer les dossiers manquants
2. ✅ Déplacer les fichiers existants
3. ✅ Créer les nouveaux fichiers (UseCases, Cubits, etc.)
4. ✅ Mettre à jour les imports

Voulez-vous que je crée un script de migration ou que je commence à implémenter une feature spécifique ?
