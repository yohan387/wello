# Structure Unifiée de l'Architecture - Welloo SDK

## 📐 Structure Générique par Feature

```
lib/src/features/[feature_name]/
│
├── presentation/                           # Couche Présentation (UI + State Management)
│   ├── cubit/
│   │   ├── [feature]_cubit.dart           # Logique state management
│   │   └── [feature]_state.dart           # Définition des états
│   │
│   ├── screens/                           # Écrans complets (pages)
│   │   ├── [feature]_screen.dart
│   │   └── [feature]_detail_screen.dart
│   │
│   └── widgets/                           # Composants réutilisables
│       ├── [feature]_card.dart
│       ├── [feature]_list_item.dart
│       └── [feature]_form.dart
│
├── domain/                                # Couche Domain (Business Logic)
│   ├── entities/                          # Objets métier purs
│   │   └── [entity].dart
│   │
│   ├── usecases/                          # Cas d'usage (actions métier)
│   │   ├── get_[entity]_usecase.dart
│   │   ├── create_[entity]_usecase.dart
│   │   ├── update_[entity]_usecase.dart
│   │   └── delete_[entity]_usecase.dart
│   │
│   └── repositories/                      # Interfaces de repositories
│       └── [feature]_repository.dart      # Abstract class
│
├── data/                                  # Couche Data (I/O)
│   ├── repositories/                      # Implémentations des repositories
│   │   └── [feature]_repository_impl.dart
│   │
│   ├── datasources/                       # Sources de données
│   │   ├── i_[feature]_remote_datasource.dart   # Interface Remote
│   │   ├── [feature]_remote_datasource.dart     # Implémentation Remote (API)
│   │   ├── i_[feature]_local_datasource.dart    # Interface Local
│   │   ├── [feature]_local_datasource.dart      # Implémentation Local (Cache/DB)
│   │   └── mock_[feature]_datasource.dart       # Mock pour tests
│   │
│   └── models/                            # Modèles de données (JSON)
│       └── [entity]_model.dart
│
└── di/                                    # Dependency Injection
    └── [feature]_injection.dart           # Enregistrement des dépendances
```

---

## 🎯 Feature 1: AUTHENTICATION

```
lib/src/features/authentication/
│
├── presentation/
│   ├── cubit/
│   │   ├── auth_cubit.dart                    # State management authentification
│   │   └── auth_state.dart                    # States: Initial, Loading, Authenticated, Unauthenticated, Error
│   │
│   ├── screens/
│   │   ├── login_screen.dart                  # Écran de connexion (optionnel)
│   │   └── register_screen.dart               # Écran d'enregistrement (optionnel)
│   │
│   └── widgets/
│       ├── auth_status_widget.dart            # Widget d'affichage du statut auth
│       └── login_form_widget.dart             # Formulaire de login (optionnel)
│
├── domain/
│   ├── entities/
│   │   └── (partagé avec shared/entities/client.dart)
│   │
│   ├── usecases/
│   │   ├── register_client_usecase.dart       # Enregistre un client avec tokens
│   │   ├── logout_usecase.dart                # Déconnexion
│   │   ├── get_current_client_usecase.dart    # Récupère le client actuel
│   │   └── check_user_registered_usecase.dart # Vérifie si utilisateur enregistré
│   │
│   └── repositories/
│       └── auth_repository.dart               # Interface abstraite
│
├── data/
│   ├── repositories/
│   │   └── auth_repository_impl.dart          # Implémentation du repository
│   │
│   ├── datasources/
│   │   ├── i_authentication_datasource.dart   # Interface
│   │   ├── authentication_remote_datasource.dart  # API calls
│   │   └── mock_authentication_datasource.dart    # Mock
│   │
│   ├── models/
│   │   └── client_model.dart                  # Modèle Client avec JSON
│   │
│   └── services/
│       ├── i_auth_token_service.dart          # Interface token service
│       ├── auth_token_service.dart            # Gestion tokens (access/refresh)
│       ├── i_client_local_storage_service.dart
│       └── client_local_storage_service.dart  # Stockage local du client
│
└── di/
    └── authentication_injection.dart          # DI pour auth
```

---

## 💰 Feature 2: WALLET

```
lib/src/features/wallet/
│
├── presentation/
│   ├── cubit/
│   │   ├── wallet_cubit.dart                  # State management wallet
│   │   └── wallet_state.dart                  # States: Initial, Loading, Loaded, Error
│   │
│   ├── screens/
│   │   ├── wallet_screen.dart                 # Écran principal du wallet
│   │   └── wallet_history_screen.dart         # Historique transactions (futur)
│   │
│   └── widgets/
│       ├── wallet_balance_card.dart           # Card affichant le solde
│       ├── wallet_info_widget.dart            # Infos du wallet
│       └── wallet_refresh_button.dart         # Bouton refresh
│
├── domain/
│   ├── entities/
│   │   └── (partagé avec shared/entities/wallet.dart)
│   │
│   ├── usecases/
│   │   ├── get_wallet_balance_usecase.dart    # Récupère le solde (cache ou API)
│   │   └── refresh_wallet_usecase.dart        # Force refresh depuis l'API
│   │
│   └── repositories/
│       └── wallet_repository.dart             # Interface abstraite
│
├── data/
│   ├── repositories/
│   │   └── wallet_repository_impl.dart        # Implémentation
│   │
│   ├── datasources/
│   │   ├── i_wallet_datasource.dart           # Interface
│   │   ├── wallet_remote_datasource.dart      # API calls
│   │   └── mock_wallet_datasource.dart        # Mock
│   │
│   └── models/
│       └── wallet_model.dart                  # Modèle Wallet avec JSON
│
└── di/
    └── wallet_injection.dart                  # DI pour wallet
```

---

## 📞 Feature 3: CONTACTS

```
lib/src/features/contacts/
│
├── presentation/
│   ├── cubit/
│   │   ├── contact_cubit.dart                 # State management contacts
│   │   └── contact_state.dart                 # States: Initial, Loading, Loaded, Error
│   │
│   ├── screens/
│   │   └── contact_selection_bottomsheet.dart # Bottom sheet de sélection
│   │
│   └── widgets/
│       ├── contact_selector_button.dart       # Bouton pour ouvrir sélection
│       ├── contact_list_item.dart             # Item de liste
│       ├── contact_search_bar.dart            # Barre de recherche
│       └── contact_avatar.dart                # Avatar du contact
│
├── domain/
│   ├── entities/
│   │   ├── contact.dart                       # Entité Contact
│   │   └── phone_criteria.dart                # Critères validation téléphone
│   │
│   ├── usecases/
│   │   ├── get_contacts_usecase.dart          # Récupère contacts (device + API)
│   │   ├── search_contacts_usecase.dart       # Recherche dans contacts
│   │   └── request_permission_usecase.dart    # Demande permission contacts (optionnel)
│   │
│   └── repositories/
│       └── contact_repository.dart            # Interface abstraite
│
├── data/
│   ├── repositories/
│   │   └── contact_repository_impl.dart       # Implémentation
│   │
│   ├── datasources/
│   │   ├── i_contact_local_datasource.dart    # Interface Local
│   │   ├── contact_local_datasource.dart      # Accès device + cache
│   │   ├── i_contact_remote_datasource.dart   # Interface Remote
│   │   ├── contact_remote_datasource.dart     # API (vérif Wello users)
│   │   └── mock_contact_datasource.dart       # Mock
│   │
│   └── models/
│       └── contact_model.dart                 # Modèle Contact avec JSON
│
└── di/
    └── contacts_injection.dart                # DI pour contacts
```

---

## 💳 Feature 4: TRANSACTIONS

```
lib/src/features/transactions/
│
├── presentation/
│   ├── cubit/
│   │   ├── transaction_cubit.dart             # State management transaction générique
│   │   ├── transaction_state.dart             # States de transaction
│   │   ├── deposit_cubit.dart                 # Cubit spécifique pour dépôt
│   │   ├── deposit_state.dart                 # States de dépôt
│   │   ├── multi_transfer_cubit.dart          # Cubit pour transferts multiples
│   │   └── multi_transfer_state.dart          # States de multi-transfert
│   │
│   ├── screens/
│   │   └── transaction_flow.dart              # Flow générique de transaction
│   │
│   └── widgets/
│       └── steps/                             # Steps du flow de transaction
│           ├── common/                        # Steps communs
│           │   ├── provider_selector_step.dart      # Sélection du provider
│           │   ├── phone_input_step.dart            # Saisie numéro de téléphone
│           │   ├── processing_step.dart             # Traitement en cours
│           │   └── summary_step.dart                # Récapitulatif
│           │
│           ├── deposit/                       # Steps spécifiques au dépôt
│           │   └── deposit_amount_input_step.dart   # Saisie montant dépôt
│           │
│           └── transfer/                      # Steps spécifiques au transfert
│               ├── recipient_input_step.dart        # Saisie destinataire
│               ├── transfer_amount_input_step.dart  # Saisie montant transfert
│               └── multi_transfer_processing_step.dart  # Traitement multi-transfert
│
├── domain/
│   ├── entities/
│   │   ├── transaction_type.dart              # Enum: Deposit, Transfer, Payment
│   │   ├── transaction_request.dart           # Abstract request
│   │   ├── deposit_request.dart               # Request pour dépôt
│   │   ├── transfer_request.dart              # Request pour transfert
│   │   ├── payment_request.dart               # Request pour paiement
│   │   ├── transaction_result.dart            # Résultat de transaction
│   │   ├── transfer_recipient.dart            # Destinataire d'un transfert
│   │   └── multi_transfer_result.dart         # Résultat multi-transfert
│   │
│   ├── usecases/
│   │   ├── process_deposit_usecase.dart       # Traite un dépôt
│   │   ├── process_transfer_usecase.dart      # Traite un transfert
│   │   ├── process_payment_usecase.dart       # Traite un paiement
│   │   └── process_wave_deposit_usecase.dart  # Dépôt Wave spécifique (avec URL)
│   │
│   └── repositories/
│       └── transaction_repository.dart        # Interface abstraite
│
├── data/
│   ├── repositories/
│   │   └── transaction_repository_impl.dart   # Implémentation
│   │
│   ├── datasources/
│   │   └── (utilise ProviderServices au lieu de datasources classiques)
│   │
│   └── models/
│       └── (utilise les entities directement pour transactions)
│
└── di/
    └── transactions_injection.dart            # DI pour transactions
```

---

## 🏪 Feature 5: PROVIDERS

```
lib/src/features/providers/
│
├── presentation/
│   └── (pas de présentation directe, utilisé via transactions)
│
├── domain/
│   └── (pas de domain spécifique, utilise services directement)
│
├── data/
│   ├── services/                              # Services provider-specific
│   │   ├── _provider_service_interface.dart   # Interface de base
│   │   ├── wave_provider_service.dart         # Service Wave
│   │   ├── wello_provider_service.dart        # Service Wello
│   │   ├── mtn_provider_service.dart          # Service MTN (futur)
│   │   ├── orange_provider_service.dart       # Service Orange (futur)
│   │   └── moov_provider_service.dart         # Service Moov (futur)
│   │
│   ├── datasources/                           # Pour métadonnées providers
│   │   ├── i_providers_datasource.dart        # Interface
│   │   ├── providers_remote_datasource.dart   # API metadata
│   │   └── mock_providers_datasource.dart     # Mock
│   │
│   └── models/
│       └── provider_metadata.dart             # Métadonnées provider
│
└── di/
    └── providers_injection.dart               # DI pour providers
```

---

## 🔧 Shared (Composants Partagés)

```
lib/src/shared/
│
├── entities/                                  # Entités partagées entre features
│   ├── client.dart                            # Client Wello
│   ├── wallet.dart                            # Wallet
│   ├── result.dart                            # Result<T> wrapper
│   └── transaction_flow_data.dart             # Données du flow transaction
│
├── widgets/                                   # Widgets réutilisables
│   ├── amount_input.dart                      # Input pour montant
│   ├── phone_input.dart                       # Input pour téléphone
│   └── currency_text.dart                     # Affichage currency formaté
│
├── constants/                                 # Constantes globales
│   ├── constants.dart                         # Constantes générales (couleurs, etc.)
│   └── transaction_limits.dart                # Limites de transactions
│
├── extensions/                                # Extensions Dart
│   └── formatting_extensions.dart             # Extensions de formatage
│
├── config/                                    # Configuration
│   └── sdk_config.dart                        # Configuration globale SDK
│
├── network/                                   # Couche réseau
│   ├── api_client.dart                        # Client HTTP de base
│   ├── authenticated_api_client.dart          # Client avec auto-refresh token
│   ├── mock_api_client.dart                   # Mock API client
│   ├── mock_api_client_adapter.dart           # Adapter pour mock
│   ├── api_response.dart                      # Wrapper de réponse API
│   ├── http_error_mapper.dart                 # Mapping erreurs HTTP
│   └── network_info.dart                      # Info connectivité réseau
│
├── errors/                                    # Gestion des erreurs
│   ├── app_exceptions.dart                    # Exceptions custom
│   └── app_failures.dart                      # Failures (pour Either)
│
├── typedefs/                                  # Type aliases
│   └── result_types.dart                      # Types Either
│
├── repository/                                # Base repository
│   └── base_repository_mixin.dart             # Mixin partagé par tous repositories
│
├── services/                                  # Services partagés
│   └── idempotency_service.dart               # Service idempotence
│
├── data/                                      # Interfaces data partagées
│   ├── i_auth_token_service.dart              # Interface token service
│   └── i_client_local_storage_service.dart    # Interface storage client
│
├── cubit/                                     # Cubit observer global
│   └── app_cubit_observer.dart                # Observer pour debugging
│
├── repo/                                      # Repository partagé
│   └── provider_repo.dart                     # Repository des providers
│
└── di/                                        # Dependency Injection global
    └── dependencies.dart                      # Container DI principal
```

---

## 📱 Example App (pour tester le SDK)

```
example/
│
├── lib/
│   ├── main.dart                              # Point d'entrée
│   │
│   ├── screens/
│   │   ├── home_screen.dart                   # Écran d'accueil
│   │   ├── demo_deposit_screen.dart           # Demo dépôt
│   │   ├── demo_transfer_screen.dart          # Demo transfert
│   │   └── demo_payment_screen.dart           # Demo paiement
│   │
│   └── widgets/
│       └── demo_button.dart                   # Bouton de demo
│
├── android/
├── ios/
└── pubspec.yaml                               # Dépendances example app
```

---

## 📊 Vue d'Ensemble - Hiérarchie Complète

```
lib/
├── welloo_sdk.dart                            # Export principal
│
└── src/
    ├── welloo_sdk.dart                        # Classe principale SDK
    │
    ├── features/                              # Features organisées par domaine
    │   ├── authentication/
    │   ├── wallet/
    │   ├── contacts/
    │   ├── transactions/
    │   └── providers/
    │
    └── shared/                                # Code partagé
        ├── entities/
        ├── widgets/
        ├── constants/
        ├── extensions/
        ├── config/
        ├── network/
        ├── errors/
        ├── typedefs/
        ├── repository/
        ├── services/
        ├── data/
        ├── cubit/
        ├── repo/
        └── di/
```

---

## 📈 Statistiques par Feature

### Authentication
- **Presentation:** 1 Cubit, 0-2 Screens, 1-2 Widgets
- **Domain:** 0 Entities (shared), 4 UseCases, 1 Repository
- **Data:** 1 Repository Impl, 2 DataSources, 1 Model, 4 Services
- **Total:** ~15 fichiers

### Wallet
- **Presentation:** 1 Cubit, 1-2 Screens, 2-3 Widgets
- **Domain:** 0 Entities (shared), 2 UseCases, 1 Repository
- **Data:** 1 Repository Impl, 2 DataSources, 1 Model
- **Total:** ~12 fichiers

### Contacts
- **Presentation:** 1 Cubit, 1 Screen, 4 Widgets
- **Domain:** 2 Entities, 2-3 UseCases, 1 Repository
- **Data:** 1 Repository Impl, 4 DataSources, 1 Model
- **Total:** ~16 fichiers

### Transactions
- **Presentation:** 3 Cubits, 1 Screen, 9 Widgets (steps)
- **Domain:** 7 Entities, 4 UseCases, 1 Repository
- **Data:** 1 Repository Impl, 0 DataSources (uses services)
- **Total:** ~22 fichiers

### Providers
- **Presentation:** 0
- **Domain:** 0
- **Data:** 1 Interface, 5 Services, 3 DataSources, 1 Model
- **Total:** ~10 fichiers

### Shared
- **Total:** ~25 fichiers

---

## 🎯 Conventions de Nommage

### Fichiers
- **Cubit:** `[feature]_cubit.dart`
- **State:** `[feature]_state.dart`
- **Screen:** `[feature]_screen.dart`
- **Widget:** `[feature]_[description]_widget.dart` ou `[description].dart`
- **UseCase:** `[action]_[entity]_usecase.dart`
- **Repository:** `[feature]_repository.dart`
- **Repository Impl:** `[feature]_repository_impl.dart`
- **DataSource Interface:** `i_[feature]_[type]_datasource.dart`
- **DataSource Impl:** `[feature]_[type]_datasource.dart`
- **Mock:** `mock_[feature]_datasource.dart`
- **Model:** `[entity]_model.dart`
- **Entity:** `[entity].dart`
- **DI:** `[feature]_injection.dart`

### Classes
- **Cubit:** `[Feature]Cubit`
- **State:** `[Feature]State`, `[Feature]Loading`, `[Feature]Loaded`, etc.
- **UseCase:** `[Action][Entity]UseCase`
- **Repository:** `[Feature]Repository`
- **Repository Impl:** `[Feature]RepositoryImpl`
- **DataSource:** `I[Feature][Type]DataSource`, `[Feature][Type]DataSource`
- **Model:** `[Entity]Model`
- **Entity:** `[Entity]`

---

## 📋 Checklist de Création d'une Nouvelle Feature

1. **Créer la structure de dossiers**
   - [ ] `presentation/cubit/`
   - [ ] `presentation/screens/`
   - [ ] `presentation/widgets/`
   - [ ] `domain/entities/`
   - [ ] `domain/usecases/`
   - [ ] `domain/repositories/`
   - [ ] `data/repositories/`
   - [ ] `data/datasources/`
   - [ ] `data/models/`
   - [ ] `di/`

2. **Domain Layer**
   - [ ] Créer les entities
   - [ ] Créer l'interface du repository
   - [ ] Créer les usecases

3. **Data Layer**
   - [ ] Créer les models
   - [ ] Créer les interfaces datasources
   - [ ] Créer les implémentations datasources
   - [ ] Créer les mocks datasources
   - [ ] Implémenter le repository

4. **Presentation Layer**
   - [ ] Créer les states
   - [ ] Créer le cubit
   - [ ] Créer les widgets
   - [ ] Créer les screens

5. **Dependency Injection**
   - [ ] Créer le fichier d'injection
   - [ ] Enregistrer toutes les dépendances
   - [ ] Ajouter l'appel dans `dependencies.dart`

6. **Tests**
   - [ ] Tests des usecases
   - [ ] Tests du repository
   - [ ] Tests du cubit
   - [ ] Tests d'intégration

---

## 🔗 Dépendances entre Features

```
┌─────────────────────────────────────────────┐
│           Transactions                       │
│  (dépend de Providers, Wallet, Contacts)    │
└────────────┬────────────────────────────────┘
             │
    ┌────────┼─────────┬──────────────────┐
    │        │         │                  │
┌───▼────┐ ┌▼────┐ ┌──▼──────┐  ┌───────▼────┐
│Providers│ │Wallet│ │Contacts │  │ Auth       │
└─────────┘ └──┬───┘ └─────────┘  └─────┬──────┘
               │                        │
               └────────────┬───────────┘
                            │
                    ┌───────▼────────┐
                    │    Shared      │
                    │  (entities,    │
                    │   network,     │
                    │   errors, etc) │
                    └────────────────┘
```

**Règles:**
- ✅ Transactions peut dépendre de Wallet, Contacts, Providers
- ✅ Toutes les features peuvent dépendre de Shared
- ❌ Shared ne dépend d'aucune feature
- ❌ Les features ne doivent pas créer de dépendances circulaires

---

## Résumé

**Total estimé par feature :**
- **Presentation:** 1-3 Cubits + 1-2 Screens + 2-9 Widgets
- **Domain:** 0-7 Entities + 2-4 UseCases + 1 Repository
- **Data:** 1 Repository Impl + 2-4 DataSources + 0-1 Model
- **DI:** 1 fichier d'injection

**Structure standardisée et prévisible pour toutes les features !**
