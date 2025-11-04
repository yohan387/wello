/// Transaction limits and constraints
library;

/// Maximum transaction amount in FCFA (1 million)
const int MAX_TRANSACTION_AMOUNT_FCFA = 1000000;

/// Maximum transaction amount in cents (1 million FCFA = 100 million cents)
const int MAX_TRANSACTION_AMOUNT_CENTS = MAX_TRANSACTION_AMOUNT_FCFA * 100;

/// Minimum transaction amount in FCFA
const int MIN_TRANSACTION_AMOUNT_FCFA = 1;

/// Minimum transaction amount in cents
const int MIN_TRANSACTION_AMOUNT_CENTS = MIN_TRANSACTION_AMOUNT_FCFA * 100;

/// Phone number length (must be 10 digits)
const int PHONE_NUMBER_LENGTH = 10;
