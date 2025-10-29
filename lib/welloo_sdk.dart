/// Welloo SDK V2 - MVC Architecture
///
/// A simplified Flutter SDK for mobile money transactions in Côte d'Ivoire.
/// Supports multiple providers (Wave, MTN, Orange, Moov) and transaction types
/// (deposit, payment, transfer).
library;

// Core exports
export 'src/welloo_sdk.dart';

// Models
export 'src/features/transactions/domain/entities/transaction_result.dart';

// Shared entities (for advanced usage)
export 'src/shared/entities/wallet.dart';
