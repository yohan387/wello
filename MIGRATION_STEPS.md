# Plan de Migration - Welloo SDK vers Clean Architecture + Cubit

## 🎯 Objectif

Migrer le SDK Welloo vers une architecture Clean unifiée avec Cubit pour le state management, sans créer de screens inutiles.

---

## 📋 Étapes de Migration

### ✅ Phase 0: Préparation (30 min)

#### 0.1. Créer la structure de dossiers
```bash
# Créer tous les dossiers nécessaires pour chaque feature

# Authentication
mkdir -p lib/src/features/authentication/presentation/cubit
mkdir -p lib/src/features/authentication/domain/usecases
mkdir -p lib/src/features/authentication/domain/repositories
mkdir -p lib/src/features/authentication/data/repositories

# Wallet
mkdir -p lib/src/features/wallet/presentation/cubit
mkdir -p lib/src/features/wallet/domain/usecases
mkdir -p lib/src/features/wallet/domain/repositories
mkdir -p lib/src/features/wallet/data/repositories

# Contacts
mkdir -p lib/src/features/contacts/presentation/cubit
mkdir -p lib/src/features/contacts/presentation/screens
mkdir -p lib/src/features/contacts/presentation/widgets
mkdir -p lib/src/features/contacts/data/datasources

# Transactions
mkdir -p lib/src/features/transactions/presentation/cubit
mkdir -p lib/src/features/transactions/presentation/screens
mkdir -p lib/src/features/transactions/presentation/widgets/steps/common
mkdir -p lib/src/features/transactions/presentation/widgets/steps/deposit
mkdir -p lib/src/features/transactions/presentation/widgets/steps/transfer
mkdir -p lib/src/features/transactions/domain/usecases
mkdir -p lib/src/features/transactions/domain/repositories
mkdir -p lib/src/features/transactions/data/repositories

# Shared
mkdir -p lib/src/shared/cubit
```

#### 0.2. Créer le Cubit Observer
```bash
# Créer le fichier observer pour le debugging
touch lib/src/shared/cubit/app_cubit_observer.dart
```

---

### 🔐 Phase 1: Authentication (2-3 heures)

**Ordre d'exécution :**

#### 1.1. Créer les UseCases (30 min)
```
✅ Créer : lib/src/features/authentication/domain/usecases/
  - register_client_usecase.dart
  - logout_usecase.dart
  - get_current_client_usecase.dart
  - check_user_registered_usecase.dart
```

**Chaque UseCase suit ce pattern :**
- Prend le repository en dépendance
- Méthode `call()` avec validation
- Retourne `Either<Failure, Success>`

#### 1.2. Créer le Repository Abstract (10 min)
```
✅ Créer : lib/src/features/authentication/domain/repositories/
  - auth_repository.dart (interface abstraite)
```

#### 1.3. Migrer le Repository Implementation (20 min)
```
✅ Renommer/Déplacer :
  lib/src/features/authentication/domain/auth_repository.dart
  → lib/src/features/authentication/data/repositories/auth_repository_impl.dart

✅ Modifier :
  - Implémenter l'interface abstraite
  - Utiliser BaseRepositoryMixin
  - Ajouter tous les paramètres dans le constructeur
```

#### 1.4. Créer le Cubit + State (30 min)
```
✅ Créer : lib/src/features/authentication/presentation/cubit/
  - auth_cubit.dart
  - auth_state.dart
```

**States :**
- `AuthInitial`
- `AuthLoading`
- `AuthNotRegistered`
- `AuthAuthenticated(Client client)`
- `AuthUnauthenticated`
- `AuthError(String message)`

**Méthodes Cubit :**
- `checkRegistration()`
- `register({accessToken, refreshToken})`
- `logout()`
- `reset()`

#### 1.5. Mettre à jour DI (15 min)
```
✅ Modifier : lib/src/features/authentication/di/authentication_injection.dart

Enregistrer :
  - AuthCubit (factory)
  - UseCases (lazy singleton)
  - AuthRepository interface → impl (lazy singleton)
  - DataSources (déjà fait)
```

#### 1.6. Mettre à jour WellooSdk (15 min)
```
✅ Modifier : lib/src/welloo_sdk.dart

Remplacer :
  - AuthRepository _authRepo → AuthCubit ou UseCases directs
  - Utiliser les nouvelles méthodes
```

#### 1.7. Tests manuels (15 min)
```
✅ Tester :
  - Enregistrement client
  - Vérification status
  - Logout
```

---

### 💰 Phase 2: Wallet (1-2 heures)

**Ordre d'exécution :**

#### 2.1. Créer les UseCases (20 min)
```
✅ Créer : lib/src/features/wallet/domain/usecases/
  - get_wallet_balance_usecase.dart
  - refresh_wallet_usecase.dart
```

#### 2.2. Créer le Repository Abstract (10 min)
```
✅ Créer : lib/src/features/wallet/domain/repositories/
  - wallet_repository.dart (interface abstraite)
```

#### 2.3. Migrer le Repository Implementation (15 min)
```
✅ Renommer/Déplacer :
  lib/src/features/wallet/domain/wallet_repository.dart
  → lib/src/features/wallet/data/repositories/wallet_repository_impl.dart

✅ Modifier :
  - Implémenter l'interface
  - Utiliser BaseRepositoryMixin
```

#### 2.4. Créer le Cubit + State (20 min)
```
✅ Créer : lib/src/features/wallet/presentation/cubit/
  - wallet_cubit.dart
  - wallet_state.dart
```

**States :**
- `WalletInitial`
- `WalletLoading`
- `WalletLoaded(Wallet wallet)`
- `WalletError(String message)`

**Méthodes Cubit :**
- `loadWallet({bool forceRefresh})`
- `refreshWallet()`
- `reset()`

#### 2.5. Mettre à jour DI (10 min)
```
✅ Modifier : lib/src/features/wallet/di/wallet_injection.dart

Enregistrer :
  - WalletCubit (factory)
  - UseCases (lazy singleton)
  - WalletRepository interface → impl (lazy singleton)
```

#### 2.6. Mettre à jour WellooSdk (10 min)
```
✅ Modifier : lib/src/welloo_sdk.dart

Remplacer :
  - WalletRepository → WalletCubit ou UseCases
```

#### 2.7. Tests manuels (15 min)
```
✅ Tester :
  - Chargement wallet
  - Refresh wallet
```

---

### 📞 Phase 3: Contacts (2-3 heures)

**Ordre d'exécution :**

#### 3.1. Créer les interfaces DataSources (20 min)
```
✅ Créer : lib/src/features/contacts/data/datasources/
  - i_contact_local_datasource.dart
  - i_contact_remote_datasource.dart
  - mock_contact_datasource.dart
```

#### 3.2. Modifier les DataSources existants (15 min)
```
✅ Modifier :
  - contact_local_datasource.dart → implémenter interface
  - contact_remote_datasource.dart → implémenter interface
```

#### 3.3. Créer le Cubit + State (30 min)
```
✅ Créer : lib/src/features/contacts/presentation/cubit/
  - contact_cubit.dart
  - contact_state.dart
```

**States :**
- `ContactInitial`
- `ContactLoading`
- `ContactLoaded(allContacts, filteredContacts, selectedContacts)`
- `ContactError(String message)`

**Méthodes Cubit :**
- `loadContacts({bool forceRefresh})`
- `searchContacts(String query)`
- `toggleSelection(Contact contact)`
- `selectAll()`
- `deselectAll()`
- `isSelected(Contact contact)`
- `reset()`

#### 3.4. Mettre à jour DI (15 min)
```
✅ Modifier : lib/src/features/contacts/di/contacts_injection.dart

Enregistrer :
  - ContactCubit (factory)
  - Interfaces datasources
  - Mock datasources si mockMode
```

#### 3.5. Migrer les Widgets (1 heure)
```
✅ Déplacer : lib/src/features/contacts/views/
  → lib/src/features/contacts/presentation/

Créer la structure :
  presentation/
    cubit/
    screens/
      - contact_selection_bottomsheet.dart
    widgets/
      - contact_selector_button.dart
      - contact_list_item.dart
      - contact_search_bar.dart
```

#### 3.6. Remplacer ContactController par ContactCubit (45 min)
```
✅ Dans chaque widget :
  - Remplacer ChangeNotifier par BlocProvider/BlocBuilder
  - Remplacer ListenableBuilder par BlocBuilder
  - Remplacer controller.method() par cubit.method()
  - Remplacer context.read<ContactController>() par context.read<ContactCubit>()
```

#### 3.7. Tests manuels (15 min)
```
✅ Tester :
  - Chargement contacts
  - Recherche
  - Sélection/Désélection
  - Bottom sheet
```

---

### 💳 Phase 4: Transactions (3-4 heures)

**Ordre d'exécution :**

#### 4.1. Créer les UseCases (1 heure)
```
✅ Créer : lib/src/features/transactions/domain/usecases/
  - process_deposit_usecase.dart
  - process_transfer_usecase.dart
  - process_payment_usecase.dart
  - (process_wave_deposit_usecase.dart déjà existe - à refactoriser)
```

#### 4.2. Créer le Repository Abstract + Impl (30 min)
```
✅ Créer : lib/src/features/transactions/domain/repositories/
  - transaction_repository.dart (interface)

✅ Créer : lib/src/features/transactions/data/repositories/
  - transaction_repository_impl.dart
```

#### 4.3. Créer les Cubits + States (1h30)
```
✅ Créer : lib/src/features/transactions/presentation/cubit/
  - transaction_cubit.dart
  - transaction_state.dart
  - deposit_cubit.dart (étend TransactionCubit)
  - deposit_state.dart
  - multi_transfer_cubit.dart
  - multi_transfer_state.dart
```

**States TransactionCubit :**
- `TransactionInitial`
- `TransactionLoadingProviders`
- `TransactionProvidersLoaded(providers)`
- `TransactionProviderSelected(providerCode)`
- `TransactionAmountSet(amount)`
- `TransactionPhoneSet(phone)`
- `TransactionProcessing`
- `TransactionSuccess(result)`
- `TransactionError(message)`

**Méthodes TransactionCubit :**
- `loadProviders()`
- `selectProvider(code)`
- `setAmount(amount)`
- `setPhoneNumber(phone)`
- `processDeposit(request)`
- `processTransfer(request)`
- `processPayment(request)`
- `reset()`

#### 4.4. Mettre à jour DI (20 min)
```
✅ Modifier : lib/src/features/transactions/di/transactions_injection.dart

Enregistrer :
  - TransactionCubit (factory)
  - DepositCubit (factory)
  - MultiTransferCubit (factory)
  - UseCases
  - Repository
```

#### 4.5. Migrer TransactionFlow et Steps (1 heure)
```
✅ Déplacer : lib/src/features/transactions/views/
  → lib/src/features/transactions/presentation/

✅ Modifier transaction_flow.dart :
  - Remplacer TransactionController par TransactionCubit
  - Remplacer DepositController par DepositCubit
  - Remplacer MultiTransferController par MultiTransferCubit
  - Utiliser BlocProvider/BlocBuilder/BlocListener

✅ Modifier tous les steps :
  - Remplacer context.read<Controller>() par context.read<Cubit>()
```

#### 4.6. Mettre à jour WellooSdk (15 min)
```
✅ Modifier : lib/src/welloo_sdk.dart

Remplacer :
  - Créer TransactionCubit/DepositCubit au lieu de controllers
  - Passer dans TransactionFlow
```

#### 4.7. Tests manuels (30 min)
```
✅ Tester :
  - Flow dépôt
  - Flow transfert
  - Flow multi-transfert
  - Flow paiement
```

---

### 🎨 Phase 5: Cubit Observer & Debugging (30 min)

#### 5.1. Créer le Cubit Observer
```
✅ Créer : lib/src/shared/cubit/app_cubit_observer.dart

Implémenter :
  - onCreate()
  - onChange()
  - onError()
  - onClose()
```

#### 5.2. Activer l'Observer
```
✅ Modifier : lib/src/welloo_sdk.dart

Dans WellooSdk.init() :
  Bloc.observer = AppCubitObserver();
```

#### 5.3. Tester le debugging
```
✅ Lancer l'app et vérifier les logs :
  🟢 Cubit créé: WalletCubit
  🔄 WalletCubit | WalletInitial → WalletLoading
  🔄 WalletCubit | WalletLoading → WalletLoaded(...)
```

---

### 🧪 Phase 6: Tests & Validation (1-2 heures)

#### 6.1. Tests unitaires (optionnel - peut être fait après)
```
✅ Créer tests avec bloc_test :
  - test/features/wallet/presentation/cubit/wallet_cubit_test.dart
  - test/features/authentication/presentation/cubit/auth_cubit_test.dart
  - etc.
```

#### 6.2. Tests d'intégration
```
✅ Tester tous les flows de bout en bout :
  - Enregistrement → Wallet → Dépôt
  - Enregistrement → Wallet → Transfert
  - Enregistrement → Wallet → Transfert multiple
  - Enregistrement → Wallet → Paiement
```

#### 6.3. Tests de régression
```
✅ Vérifier que tout fonctionne comme avant :
  - Contacts
  - Wave deposit avec URL
  - Multi-transfer
  - Permissions
```

---

### 🧹 Phase 7: Nettoyage (30 min)

#### 7.1. Supprimer anciens fichiers
```
✅ Supprimer :
  - lib/src/features/contacts/controllers/contact_controller.dart
  - lib/src/features/transactions/controllers/transaction_controller.dart
  - lib/src/features/transactions/controllers/deposit_controller.dart
  - lib/src/features/transactions/controllers/multi_transfer_controller.dart
  - Tout dossier "views/" qui a été migré vers "presentation/"
```

#### 7.2. Vérifier les imports
```
✅ Chercher et remplacer les anciens imports :
  - features/.../controllers/ → features/.../presentation/cubit/
  - features/.../views/ → features/.../presentation/
```

#### 7.3. Lancer flutter analyze
```bash
flutter analyze
```

#### 7.4. Formater le code
```bash
dart format lib/
```

---

## 📊 Résumé des Phases

| Phase | Feature | Temps Estimé | Difficulté |
|-------|---------|--------------|------------|
| 0 | Préparation | 30 min | ⭐ Facile |
| 1 | Authentication | 2-3 h | ⭐⭐ Moyenne |
| 2 | Wallet | 1-2 h | ⭐ Facile |
| 3 | Contacts | 2-3 h | ⭐⭐⭐ Moyenne |
| 4 | Transactions | 3-4 h | ⭐⭐⭐⭐ Complexe |
| 5 | Observer | 30 min | ⭐ Facile |
| 6 | Tests | 1-2 h | ⭐⭐ Moyenne |
| 7 | Nettoyage | 30 min | ⭐ Facile |

**Total estimé : 11-16 heures**

---

## 🎯 Ordre Recommandé d'Exécution

### Option 1 : Par Difficulté Croissante (Recommandé)
```
1. Préparation (0)
2. Wallet (2) - Simple pour apprendre
3. Authentication (1) - Moyenne
4. Contacts (3) - Moyenne avec UI
5. Transactions (4) - Complexe avec UI
6. Observer (5)
7. Tests (6)
8. Nettoyage (7)
```

### Option 2 : Par Dépendances
```
1. Préparation (0)
2. Observer (5) - Pour debugging
3. Authentication (1) - Base
4. Wallet (2) - Dépend de Auth
5. Contacts (3) - Indépendant
6. Transactions (4) - Dépend de Auth, Wallet, Contacts
7. Tests (6)
8. Nettoyage (7)
```

---

## 🛠️ Commandes Utiles

### Créer les dossiers (Windows)
```bash
# Tout d'un coup
mkdir lib\src\features\authentication\presentation\cubit
mkdir lib\src\features\authentication\domain\usecases
mkdir lib\src\features\authentication\domain\repositories
mkdir lib\src\features\authentication\data\repositories

mkdir lib\src\features\wallet\presentation\cubit
mkdir lib\src\features\wallet\domain\usecases
mkdir lib\src\features\wallet\domain\repositories
mkdir lib\src\features\wallet\data\repositories

mkdir lib\src\features\contacts\presentation\cubit
mkdir lib\src\features\contacts\presentation\screens
mkdir lib\src\features\contacts\presentation\widgets
mkdir lib\src\features\contacts\data\datasources

mkdir lib\src\features\transactions\presentation\cubit
mkdir lib\src\features\transactions\presentation\screens
mkdir lib\src\features\transactions\presentation\widgets\steps\common
mkdir lib\src\features\transactions\presentation\widgets\steps\deposit
mkdir lib\src\features\transactions\presentation\widgets\steps\transfer
mkdir lib\src\features\transactions\domain\usecases
mkdir lib\src\features\transactions\domain\repositories
mkdir lib\src\features\transactions\data\repositories

mkdir lib\src\shared\cubit
```

### Vérifier la migration
```bash
# Analyser le code
flutter analyze

# Vérifier les tests
flutter test

# Lancer l'exemple
cd example
flutter run
```

---

## ✅ Checklist de Migration

### Préparation
- [ ] Créer tous les dossiers nécessaires
- [ ] Créer app_cubit_observer.dart
- [ ] Commit initial avant migration

### Authentication
- [ ] Créer 4 UseCases
- [ ] Créer AuthRepository (abstract)
- [ ] Migrer vers AuthRepositoryImpl
- [ ] Créer AuthCubit + AuthState
- [ ] Mettre à jour authentication_injection.dart
- [ ] Mettre à jour welloo_sdk.dart
- [ ] Tester manuellement

### Wallet
- [ ] Créer 2 UseCases
- [ ] Créer WalletRepository (abstract)
- [ ] Migrer vers WalletRepositoryImpl
- [ ] Créer WalletCubit + WalletState
- [ ] Mettre à jour wallet_injection.dart
- [ ] Mettre à jour welloo_sdk.dart
- [ ] Tester manuellement

### Contacts
- [ ] Créer interfaces DataSources
- [ ] Créer mock DataSource
- [ ] Modifier DataSources existants
- [ ] Créer ContactCubit + ContactState
- [ ] Mettre à jour contacts_injection.dart
- [ ] Migrer structure views/ → presentation/
- [ ] Remplacer ContactController par ContactCubit dans widgets
- [ ] Tester manuellement

### Transactions
- [ ] Créer 4 UseCases
- [ ] Créer TransactionRepository + impl
- [ ] Créer TransactionCubit + State
- [ ] Créer DepositCubit + State
- [ ] Créer MultiTransferCubit + State
- [ ] Mettre à jour transactions_injection.dart
- [ ] Migrer structure views/ → presentation/
- [ ] Remplacer controllers par cubits dans TransactionFlow
- [ ] Remplacer controllers par cubits dans tous les steps
- [ ] Mettre à jour welloo_sdk.dart
- [ ] Tester manuellement

### Observer & Tests
- [ ] Implémenter AppCubitObserver
- [ ] Activer observer dans WellooSdk.init()
- [ ] Vérifier logs de debugging
- [ ] Écrire tests unitaires (optionnel)
- [ ] Tests d'intégration complets
- [ ] Tests de régression

### Nettoyage
- [ ] Supprimer anciens controllers
- [ ] Supprimer dossiers views/ vides
- [ ] Vérifier imports
- [ ] flutter analyze sans erreur
- [ ] dart format
- [ ] Commit final

---

## 🚨 Points d'Attention

### Pièges à Éviter
1. **Ne pas oublier part/part of** dans les states
2. **BlocProvider au bon niveau** (créer une nouvelle instance)
3. **BlocListener pour événements ponctuels** (navigation, snackbar)
4. **Fermer les cubits** dans dispose si créés manuellement
5. **Equatable dans les states** pour comparaison correcte
6. **Factory dans DI** pour les cubits (pas singleton)

### Best Practices
1. **Commit après chaque phase** réussie
2. **Tester immédiatement** après chaque migration
3. **Garder l'app fonctionnelle** à chaque étape
4. **Logger avec AppCubitObserver** pour debug
5. **Écrire des tests** au fur et à mesure

---

## 📚 Ressources

### Documentation
- [Bloc Library](https://bloclibrary.dev)
- [Cubit vs Bloc](https://bloclibrary.dev/#/coreconcepts?id=cubit-vs-bloc)
- [bloc_test Package](https://pub.dev/packages/bloc_test)

### Guides créés
- `CUBIT_ARCHITECTURE_GUIDE.md` - Guide complet Cubit
- `ARCHITECTURE_REFACTORING_PLAN.md` - Plan architecture
- `FINAL_STRUCTURE_WITH_FILES.md` - Structure finale

---

## Prêt à Commencer ? 🚀

**Prochaine étape :** Phase 0 - Préparation (création des dossiers)

Voulez-vous que je commence par créer les dossiers et le Cubit Observer ?
