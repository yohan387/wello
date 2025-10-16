enum TransactionStatus {
  /// Transaction en cours de traitement
  inProgress,

  /// Transaction traité avec succès
  succeeded,

  /// Transaction annulé par l'utilisateur ou le marchand
  canceled,

  /// Erreur
  failed,
}

enum ApiMethod { get, post, put, delete, unknown }
