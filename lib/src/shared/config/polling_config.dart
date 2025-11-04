/// Configuration pour le polling des statuts de transaction
class PollingConfig {
  /// Nombre maximum de tentatives de polling
  final int maxAttempts;

  /// Délai entre chaque tentative de polling
  final Duration interval;

  /// Timeout pour chaque requête de vérification
  final Duration timeout;

  const PollingConfig({
    this.maxAttempts = 3,
    this.interval = const Duration(seconds: 3),
    this.timeout = const Duration(seconds: 10),
  });

  /// Configuration par défaut
  static const PollingConfig defaultConfig = PollingConfig();

  /// Configuration pour Wave (plus de tentatives car API plus lente)
  static const PollingConfig waveConfig = PollingConfig(
    maxAttempts: 10,
    interval: Duration(seconds: 2),
  );

  /// Configuration pour Wello
  static const PollingConfig welloConfig = PollingConfig(
    maxAttempts: 3,
    interval: Duration(seconds: 3),
  );
}
