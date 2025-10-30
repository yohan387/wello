/// SDK Welloo
///
/// Un SDK Flutter simplifié pour les transactions d'argent mobile.
/// Prend en charge plusieurs fournisseurs (Wave, MTN, Orange, Moov) et types de transactions
/// (dépôt, paiement, transfert).
library;

// Core exports
export 'src/welloo_sdk.dart';

// Models
export 'src/features/transactions/domain/entities/transaction_result.dart';

// Shared entities (for advanced usage)
export 'src/shared/entities/wallet.dart';
