# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Welloo SDK** is a Flutter SDK package for mobile money transactions in Ivory Coast (Côte d'Ivoire). It provides a unified interface for multiple payment providers (Wave, MTN, Orange, Moov, Wello) and supports three transaction types: deposits, transfers, and payments.

This is a **Flutter package** (not an app) with an example app for testing.

## Development Commands

### Setup
```bash
flutter pub get
```

### Code Quality
```bash
flutter analyze
```

### Testing
The example app serves as the test environment:
```bash
cd example
flutter run
```

### Build Example App
```bash
cd example
flutter build apk  # Android
flutter build ios  # iOS
```

## Architecture

### Clean Architecture with Feature-Based Organization

The SDK follows Clean Architecture principles with feature-based modules:

```
lib/src/
├── features/              # Feature modules (domain-driven)
│   ├── authentication/    # User registration, token management
│   ├── contacts/         # Contact selection with phone validation
│   ├── providers/        # Payment provider integrations
│   ├── transactions/     # Transaction flows (deposit, transfer, payment)
│   └── wallet/           # Wallet data management
└── shared/               # Cross-cutting concerns
    ├── di/              # Dependency injection (GetIt)
    ├── network/         # API clients with auto token refresh
    ├── entities/        # Shared domain models
    └── widgets/         # Reusable UI components
```

### Feature Module Structure (Clean Architecture)

Each feature follows this layered structure:

```
feature/
├── domain/              # Business logic layer
│   ├── entities/       # Pure domain models
│   ├── usecases/       # Business use cases
│   └── repo/           # Repository interfaces
├── data/               # Data access layer
│   ├── datasources/    # Remote/local data sources
│   ├── models/         # Data models with JSON serialization
│   └── repo/           # Repository implementations
├── views/              # Presentation layer
│   ├── screens/        # Full-screen widgets
│   ├── widgets/        # Feature-specific components
│   └── steps/          # Transaction flow steps
├── controllers/        # State management (ChangeNotifier)
└── di/                 # Feature dependency injection
    └── *_injection.dart
```

## Key Architectural Patterns

### 1. Dependency Injection with GetIt

Central service locator pattern:
- `lib/src/shared/di/dependencies.dart` - Main DI container
- Each feature has `*_injection.dart` that registers its dependencies
- Use `sl<Type>()` to resolve dependencies (from get_it)

### 2. Repository Pattern

Features use repositories with Either<Failure, Success> return types:
- Abstract repository interfaces in `domain/repo/`
- Implementations in `data/repo/`
- Data sources (remote/local) in `data/datasources/`
- Mock data sources available (controlled by `SdkConfig.mockMode`)

### 3. Authentication & Token Management

Critical authentication flow:
- `AuthenticatedApiClient` wraps all authenticated API calls
- Automatically detects 401/403 errors and refreshes tokens
- `AuthTokenService` handles token storage and refresh logic
- Tokens stored in SharedPreferences with automatic expiration checks

### 4. Provider Service Pattern

Each payment provider implements `BaseProviderService`:
- `WaveProviderService` - Wave mobile money (deposits)
- `WelloProviderService` - Internal transfers
- Other providers: MTN, Orange, Moov

Services are resolved via `ProviderRepository` based on provider code.

### 5. Transaction Flow Architecture

Generic `TransactionFlow` widget handles all transaction types:
- Uses step-based navigation (provider selection → amount → phone → processing)
- `TransactionController` manages flow state
- `DepositController` extends with Wave-specific logic
- `MultiTransferController` handles batch transfers to multiple contacts

## Important Constants & Configuration

### Phone Number Validation

Defined in `lib/src/shared/constants/constants.dart`:
```dart
kCriteriaList = [
  PhoneCriteria(countryCode: '225', phonePrefixes: ['01', '05', '07'], phoneLength: 10),
  PhoneCriteria(countryCode: null, phonePrefixes: ['01', '05', '07'], phoneLength: 8),
]
```

### Provider Codes
```dart
ProvidersCode.mtn = "OP002"
ProvidersCode.moov = "OP003"
ProvidersCode.welloo = "OP005"
ProvidersCode.wave = "OP004"
ProvidersCode.orange = "OP001"
```

### Transaction Limits
See `lib/src/shared/constants/transaction_limits.dart` for min/max amounts.

## SDK Initialization & Usage

### Initialization
```dart
await WellooSdk.init(mockMode: false);  // true for testing
```

### Registration
```dart
final sdk = WellooSdk();
await sdk.registerClient(
  accessToken: "jwt_access_token",
  refreshToken: "jwt_refresh_token",
);
```

### Transaction Flows
```dart
// Deposit
final result = await sdk.initDeposit(context: context);

// Transfer
final result = await sdk.initTransfer(context: context);

// Payment
final result = await sdk.initPayment(context: context, merchantId: "...");
```

Each returns a `TransactionResult` with status (success/failed/canceled).

## Contact Selection Feature

Comprehensive contact management system:
- Fetches device contacts with `flutter_contacts` package
- Validates phone numbers against `kCriteriaList`
- Checks Wello registration status via backend API
- Local caching with SharedPreferences
- Provides ready-to-use widgets: `ContactSelectorButton`, `ContactSelectionBottomSheet`

See [CONTACTS_FEATURE_README.md](CONTACTS_FEATURE_README.md) for detailed documentation.

## Network Layer

### API Client Hierarchy
1. `ApiClient` - Base HTTP client
2. `AuthenticatedApiClient` - Adds automatic token refresh on 401/403
3. `MockApiClient` - Simulated responses for testing

### Error Handling
- Custom exceptions: `ServerException`, `NetworkException`, `AuthenticationException`
- Mapped to `Failure` objects with user-friendly messages
- `HttpErrorMapper` centralizes error response parsing

## Testing & Mock Mode

Enable mock mode for testing without backend:
```dart
await WellooSdk.init(mockMode: true);
```

This uses:
- `MockApiClient` with configurable delays and failure rates
- Mock data sources (`Mock*RemoteDataSource` classes)
- Simulated transaction processing

## API Integration

### Base URLs
- Wello transfers: `https://api-transaction-dev.finapay.net/api/service-transaction/v2`
- Wave deposits: `https://api.wave.com/v1` (check WaveProviderService for exact endpoints)

### Authentication
All authenticated requests use Bearer token via `AuthenticatedApiClient`.

### Token Refresh Flow
1. Request fails with 401/403
2. `AuthenticatedApiClient` detects auth error
3. Calls `AuthTokenService.refreshTokens()`
4. Retries original request with new token
5. If refresh fails, throws `AuthenticationException`

## Key Files to Understand

1. `lib/src/welloo_sdk.dart` - Main SDK entry point
2. `lib/src/shared/di/dependencies.dart` - Dependency injection setup
3. `lib/src/features/transactions/views/transaction_flow.dart` - Generic transaction UI
4. `lib/src/shared/network/authenticated_api_client.dart` - Auto token refresh
5. `lib/src/features/providers/services/wello_provider_service.dart` - Wello API integration
6. `lib/src/features/providers/services/wave_provider_service.dart` - Wave API integration

## Common Development Tasks

### Adding a New Provider
1. Create `*_provider_service.dart` extending `BaseProviderService`
2. Implement required transaction methods
3. Register in `ProvidersInjection.init()`
4. Add provider code to `ProvidersCode` constants

### Adding a New Transaction Type
1. Add enum value to `TransactionType`
2. Create `*Request` class extending `TransactionRequest`
3. Add step widgets in `features/transactions/views/steps/`
4. Update `TransactionFlow._buildSteps()` logic
5. Implement provider service method

### Modifying Phone Validation
Update `kCriteriaList` in `lib/src/shared/constants/constants.dart`.

## Known Issues

Currently 16 lint warnings from `flutter analyze`:
- 10 warnings about deprecated `withOpacity()` (should use `withValues()`)
- 5 warnings about constant naming conventions
- 1 unintended HTML in doc comment

## Dependencies

Core packages:
- `flutter_bloc` / `bloc` - Not actively used (legacy, use ChangeNotifier controllers instead)
- `get_it` - Dependency injection
- `dartz` - Functional programming (Either type)
- `equatable` - Value equality
- `http` - HTTP client
- `shared_preferences` - Local storage
- `flutter_contacts` - Device contacts access
- `connectivity_plus` - Network status
- `permission_handler` - Runtime permissions
- `url_launcher` - External URLs (Wave redirect flows)
- `crypto` - Hashing for idempotency keys

## Git Workflow

Current branch: `dev`
Main branch: `v3`

When creating PRs, target the `v3` branch.
