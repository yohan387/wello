# Documentation des APIs - Wello SDK V3

## Vue d'ensemble

Ce document décrit tous les appels API utilisés dans le SDK Wello V3, basés sur l'ancienne version (wello-data-source-preview-version). Tous les mappings ont été vérifiés et corrigés pour correspondre exactement aux réponses API réelles.

**Convention :**
- ✅ **API retourne des champs en français** (ex: `solde`, `libelle`, `montant_a_debiter`)
- ✅ **Code Dart utilise des noms en anglais** (ex: `balance`, `displayName`, `amount`)
- ✅ **Mapping explicite dans les méthodes `fromJson()`**

---

## 1. AUTHENTIFICATION

### 1.1 Récupération des informations utilisateur

**Endpoint:** `GET /api/user/me`
**Base URL:** `https://api-main-dev.finapay.net`
**Fichier:** [authentication_remote_data_source.dart](lib/src/features/authentication/data/authentication_remote_data_source.dart)
**Référence ancienne version:** `wello-data-source-preview-version/data/datasources/remote/finapay_backend/backend_data_source.dart:30-38`

#### Headers (Request)
```json
{
  "Authorization": "Bearer {accessToken}"
}
```

#### Response (JSON de l'API)
```json
{
  "preferred_username": "0123456789",
  "wallet": {
    "id": "wallet-id-123",
    "id_user": "user-id-456",
    "telephone": "0123456789",
    "devise": "XOF",
    "type_wallet": "grand-public",
    "balance": 50000,
    "client": {
      "id": "client-id",
      "nom": "Doe",
      "prenoms": "John",
      "statusKyc": {
        "libelle": "OK"
      }
    }
  }
}
```

#### Mapping vers Client (Dart)
```dart
// Fichier: lib/src/shared/entities/client.dart:25-34
Client.fromJson(Map<String, dynamic> json) {
  final walletData = json['wallet'];
  final clientData = walletData['client'];

  return Client(
    nom: clientData['nom'],                                // ✅ Français
    prenoms: clientData['prenoms'],                        // ✅ Français
    isKycOk: clientData['statusKyc']?['libelle'] == 'OK',  // ✅ Corrigé
    wallet: Wallet.fromJson(walletData),
  );
}
```

#### Mapping vers Wallet (Dart)
```dart
// Fichier: lib/src/shared/entities/wallet.dart:19-24
Wallet.fromJson(Map<String, dynamic> json) {
  return Wallet(
    id: json['id'],
    telephone: json['telephone'],
    solde: (json['balance'] as num).toDouble(),  // ✅ 'balance' pour cet endpoint
  );
}
```

**Propriétés:**
- `nom` (String) - Nom de famille
- `prenoms` (String) - Prénoms
- `isKycOk` (bool) - Status KYC = 'OK'
- `wallet.solde` (double) - Solde en FCFA

---

## 2. WALLET (PORTEFEUILLE)

### 2.1 Récupération du solde uniquement

**Endpoint:** `GET /api/soldeWallet/{walletId}`
**Base URL:** `https://api-main-dev.finapay.net`
**Fichier:** [wallet_remote_datasource.dart](lib/src/features/wallet/data/wallet_remote_datasource.dart:27)
**Référence ancienne version:** `wello-data-source-preview-version/data/datasources/remote/finapay_backend/backend_data_source.dart:132-141`

#### Path Parameters
- `walletId` (String) - ID du wallet

#### Headers (Request)
```json
{
  "Authorization": "Bearer {accessToken}"
}
```

#### Response (JSON de l'API)
```json
{
  "solde": 50000.0
}
```

#### Mapping (Dart)
```dart
// Fichier: lib/src/features/wallet/data/wallet_remote_datasource.dart:35-40
final double balance = (response.data['solde'] as num?)?.toDouble() ?? 0.0;
final wallet = Wallet(
  id: walletId,
  telephone: '',  // Non fourni par cet endpoint
  solde: balance,
);
```

**⚠️ CORRECTIONS EFFECTUÉES:**
1. Endpoint: `/api/wallet/balance` → `/api/soldeWallet/{walletId}` ✅
2. Réponse: Retourne seulement `{ "solde": number }`, pas un objet Wallet complet ✅

---

## 3. PROVIDERS (OPÉRATEURS DE PAIEMENT)

### 3.1 Liste des providers disponibles

**Endpoint:** `GET /api/operateurs/groupe?type_transaction={type}`
**Base URL:** `https://api-main-dev.finapay.net`
**Fichier:** [providers_remote_data_source.dart](lib/src/features/providers/datasources/providers_remote_data_source.dart)
**Référence ancienne version:** `wello-data-source-preview-version/data/datasources/remote/finapay_backend/backend_data_source.dart:66-129`

#### Query Parameters
- `type_transaction` (string):
  - `"deposit"` - Dépôt
  - `"withdrawal"` - Retrait
  - `"paiement"` - Paiement
  - `"transfert"` - Transfert

#### Headers (Request)
```json
{
  "Content-Type": "application/json",
  "Authorization": "Bearer {token}" // Optionnel
}
```

#### Response (JSON de l'API)
```json
{
  "groupe_1": [
    {
      "code": "OP005",
      "libelle": "Wello",
      "logo": "https://...",
      "frais": 0.0,
      "commission": 0.0,
      "type_frais": "pourcentage",
      "is_available": true,
      "prefix_tel": ["01", "05", "07"]
    }
  ]
}
```

#### Mapping vers ProviderMetadata (Dart)
```dart
// Fichier: lib/src/features/providers/datasources/providers_remote_data_source.dart:54-67
ProviderMetadata(
  code: providerData['code'],
  displayName: providerData['libelle'],                     // ✅ 'libelle' → displayName
  logoUrl: providerData['logo'] ?? '',                      // ✅ 'logo' → logoUrl
  fees: (providerData['frais'] as num?)?.toDouble() ?? 0.0, // ✅ 'frais' → fees
  commission: (providerData['commission'] as num?)?.toDouble() ?? 0.0,
  usePercentageForCommission: providerData['type_frais'] == 'pourcentage', // ✅ Corrigé
  isAvailable: providerData['is_available'] ?? false,
  phoneNumberPrefixes: (providerData['prefix_tel'] as List?)?.cast<String>() ?? [],
);
```

**⚠️ CORRECTION EFFECTUÉE:**
- `type_frais == 'percentage'` → `type_frais == 'pourcentage'` ✅ (Français)

**Mapping des champs:**
| Champ API (français) | Propriété Dart | Type | Description |
|---------------------|----------------|------|-------------|
| `code` | `code` | String | Code du provider (ex: OP005) |
| `libelle` | `displayName` | String | Nom d'affichage |
| `logo` | `logoUrl` | String | URL du logo |
| `frais` | `fees` | double | Frais de transaction |
| `commission` | `commission` | double | Commission |
| `type_frais` | `usePercentageForCommission` | bool | `"pourcentage"` ou autre |
| `is_available` | `isAvailable` | bool | Disponibilité |
| `prefix_tel` | `phoneNumberPrefixes` | List<String> | Préfixes téléphone |

---

## 4. TRANSACTIONS

### 4.1 Transfert Wello (Wello-to-Wello)

**Endpoint:** `POST /api/service-transaction/v2/transfert`
**Base URL:** `https://api-transaction-dev.finapay.net`
**Fichier:** [wello_provider_service.dart](lib/src/features/providers/services/wello_provider_service.dart:41)
**Référence ancienne version:** `wello-data-source-preview-version/data/datasources/remote/transaction_service/finapay_service.dart:56-91`

#### Headers (Request)
```json
{
  "idempotency-key": "unique-key-123"
}
```

#### Body (Request)
```json
{
  "montant_a_debiter": 50000,
  "operator": "finapay-ci",
  "wallet_cible": "0987654321",
  "wallet_source": "0123456789"
}
```

**Mapping depuis TransferRequest:**
```dart
{
  "montant_a_debiter": request.amount,                // ✅ amount → montant_a_debiter
  "operator": "finapay-ci",
  "wallet_cible": request.recipientPhoneNumber,       // ✅ recipientPhoneNumber → wallet_cible
  "wallet_source": request.senderPhoneNumber,         // ✅ senderPhoneNumber → wallet_source
}
```

#### Response (JSON de l'API)
```json
{
  "reference": "txn-abc123"
}
```

**⚠️ CORRECTION EFFECTUÉE:**
- Endpoint: `/transfer` → `/transfert` ✅ (Français)

---

### 4.2 Dépôt Wave (Money-In)

**Endpoint:** `POST /api/service-transaction/v2/deposit`
**Base URL:** `https://api-transaction-dev.finapay.net`
**Fichier:** [wave_provider_service.dart](lib/src/features/providers/services/wave_provider_service.dart)
**Référence ancienne version:** `wello-data-source-preview-version/data/datasources/remote/transaction_service/wave_service.dart:17-56`

#### Headers (Request)
```json
{
  "idempotency-key": "unique-key-123"
}
```

#### Body (Request)
```json
{
  "wallet": "0123456789",
  "operator": "wave-ci",
  "restrict_payer_mobile": "+2250987654321",
  "montant_a_debiter_operateur": 50000
}
```

**Mapping depuis DepositRequest:**
```dart
{
  "wallet": request.senderPhoneNumber,
  "operator": "wave-ci",
  "restrict_payer_mobile": "+225${request.receiverPhoneNumber}",
  "montant_a_debiter_operateur": request.amount,
}
```

#### Response (JSON de l'API)
```json
{
  "reference": "wave-txn-123",
  "payload": {
    "launch_url": "https://wave.com/pay?..."
  }
}
```

**Mapping:**
```dart
WaveDepositResult(
  transactionId: response.get<String>('reference'),
  status: TransactionStatus.inProgress,
  launchUrl: response.data['payload']['launch_url'],
  timestamp: DateTime.now(),
);
```

---

### 4.3 Transfert/Retrait Wave (Money-Out)

**Endpoint:** `POST /api/service-transaction/v2/withdrawal`
**Base URL:** `https://api-transaction-dev.finapay.net`
**Fichier:** [wave_provider_service.dart](lib/src/features/providers/services/wave_provider_service.dart)
**Référence ancienne version:** `wello-data-source-preview-version/data/datasources/remote/transaction_service/wave_service.dart:96-132`

#### Headers (Request)
```json
{
  "idempotency-key": "unique-key-123"
}
```

#### Body (Request)
```json
{
  "operator": "wave-ci",
  "restrict_payer_mobile": "+2250987654321",
  "montant_a_crediter_operateur": 50000,
  "wallet": "0123456789"
}
```

**Mapping depuis TransferRequest:**
```dart
{
  "operator": "wave-ci",
  "restrict_payer_mobile": "+225${request.recipientPhoneNumber}",
  "montant_a_crediter_operateur": request.amount,
  "wallet": request.senderPhoneNumber,
}
```

#### Response (JSON de l'API)
```json
{
  "reference": "wave-txn-456"
}
```

---

## 5. CONTACTS

### 5.1 Vérification des utilisateurs Wello

**Endpoint:** `POST /api/check`
**Base URL:** `https://api-main-dev.finapay.net`
**Fichier:** [contact_remote_datasource.dart](lib/src/features/contacts/data/datasources/contact_remote_datasource.dart:22)

**Note:** Cet endpoint n'existe pas dans l'ancienne version - c'est une API mockée.

#### Headers (Request)
```json
{
  "Content-Type": "application/json"
}
```

#### Body (Request)
```json
{
  "phone": [
    "0123456789",
    "0987654321"
  ]
}
```

#### Response (JSON de l'API)
```json
{
  "welloUsers": [
    "0123456789"
  ]
}
```

---

## 6. RÉSUMÉ DES CORRECTIONS

### ✅ Corrections appliquées

1. **Client.fromJson()** - Ligne 32
   - ❌ Avant: `clientData['kyc_status'] == 'validé'`
   - ✅ Après: `clientData['statusKyc']?['libelle'] == 'OK'`

2. **WalletRemoteDataSource.getBalance()** - Ligne 27
   - ❌ Avant: `url: '$_baseUrl/api/wallet/balance'`
   - ✅ Après: `url: '$_baseUrl/api/soldeWallet/$walletId'`
   - ✅ Parsing: Créer Wallet directement depuis `{ "solde": number }`

3. **ProvidersRemoteDataSource** - Ligne 63
   - ❌ Avant: `providerData['type_frais'] == 'percentage'`
   - ✅ Après: `providerData['type_frais'] == 'pourcentage'`

4. **WelloProviderService.processTransfer()** - Ligne 41
   - ❌ Avant: `url: '$_baseUrl/transfer'`
   - ✅ Après: `url: '$_baseUrl/transfert'`

### ✅ Déjà corrects (aucune modification nécessaire)

- **Wallet.fromJson()** - Utilise `'balance'` pour l'endpoint `/api/user/me` ✅
- **WaveProviderService** - Tous les champs français corrects ✅
- **Transaction body parameters** - Tous en français ✅

---

## 7. TABLEAU RÉCAPITULATIF COMPLET

| Feature | Method | Endpoint | Champs API (français) | Statut |
|---------|--------|----------|----------------------|--------|
| Auth | GET | `/api/user/me` | `nom`, `prenoms`, `statusKyc.libelle`, `balance` | ✅ Corrigé |
| Wallet Balance | GET | `/api/soldeWallet/{id}` | `solde` | ✅ Corrigé |
| Providers | GET | `/api/operateurs/groupe` | `libelle`, `frais`, `type_frais="pourcentage"` | ✅ Corrigé |
| Wello Transfer | POST | `/transfert` | `montant_a_debiter`, `wallet_cible`, `wallet_source` | ✅ Corrigé |
| Wave Deposit | POST | `/deposit` | `montant_a_debiter_operateur`, `restrict_payer_mobile` | ✅ OK |
| Wave Transfer | POST | `/withdrawal` | `montant_a_crediter_operateur`, `restrict_payer_mobile` | ✅ OK |
| Contacts | POST | `/check` | `phone`, `welloUsers` | ✅ Implémenté (nouveau) |

---

## 8. CONVENTIONS DE NOMMAGE

### Règles dans le code

1. **Endpoints en français** - `/transfert`, `/soldeWallet`
2. **Paramètres API en français** - `montant_a_debiter`, `type_frais="pourcentage"`
3. **Valeurs de réponse en français** - `statusKyc.libelle == "OK"`, `solde`
4. **Code Dart en anglais** - `displayName`, `usePercentageForCommission`, `isKycOk`

---

**Dernière mise à jour:** 2025-11-02
**Version SDK:** V3
**Basé sur:** wello-data-source-preview-version
**Auteur:** Claude Code Assistant
