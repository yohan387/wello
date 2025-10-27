/// Welloo SDK V2 - MVC Architecture
///
/// A simplified Flutter SDK for mobile money transactions in Côte d'Ivoire.
/// Supports multiple providers (Wave, MTN, Orange, Moov) and transaction types
/// (deposit, withdraw, payment, transfer).
library;

// Core exports
export 'src/welloo_sdk.dart';

// Models
export 'src/core/models/transaction_type.dart';
export 'src/core/models/transaction_request.dart';
export 'src/core/models/transaction_result.dart';
export 'src/core/models/provider_metadata.dart';

// Shared entities (for advanced usage)
export 'src/shared/entities/client.dart';
export 'src/shared/entities/wallet.dart';
export 'src/shared/entities/contact.dart';

// Error handling
export 'src/shared/errors/error.dart';
export 'src/shared/errors/user_exceptions.dart';
