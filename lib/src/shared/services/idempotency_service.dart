import 'dart:collection';
import 'package:crypto/crypto.dart';
import 'dart:convert';

/// Service de gestion centralisée des clés d'idempotence
///
/// Ce service garantit que chaque transaction possède une clé unique
/// et permet de vérifier si une clé a déjà été utilisée pour éviter
/// les doubles transactions.
class IdempotencyService {
  // Cache des clés utilisées avec leur timestamp
  final Map<String, DateTime> _usedKeys = {};

  // Durée de rétention des clés en cache (par défaut 24h)
  final Duration _retentionDuration;

  IdempotencyService({Duration retentionDuration = const Duration(hours: 24)})
    : _retentionDuration = retentionDuration;

  /// Génère une clé d'idempotence unique basée sur les données de la requête
  ///
  /// Format: {prefix}_{contentHash}_{timestamp}
  /// - prefix: identifiant du provider ou type de transaction
  /// - contentHash: hash SHA256 des données de la requête
  /// - timestamp: milliseconds depuis epoch
  ///
  /// Exemple: wave_a3f2e9b1_1730304567890
  String generateKey({
    required String prefix,
    required Map<String, dynamic> requestData,
  }) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final contentHash = _computeHash(requestData);
    final key = '${prefix}_${contentHash}_$timestamp';

    // Enregistre la clé comme utilisée
    _usedKeys[key] = DateTime.now();

    // Nettoie les anciennes clés si nécessaire
    _cleanupOldKeys();

    return key;
  }

  /// Génère une clé d'idempotence déterministe (même données = même clé)
  ///
  /// Utile pour les retry : si la même requête est rejouée,
  /// elle générera la même clé d'idempotence
  String generateDeterministicKey({
    required String prefix,
    required Map<String, dynamic> requestData,
  }) {
    final contentHash = _computeHash(requestData);
    final key = '${prefix}_$contentHash';

    _usedKeys[key] = DateTime.now();
    _cleanupOldKeys();

    return key;
  }

  /// Vérifie si une clé d'idempotence a déjà été utilisée
  bool hasBeenUsed(String key) {
    _cleanupOldKeys();
    return _usedKeys.containsKey(key);
  }

  /// Marque une clé comme utilisée manuellement
  void markAsUsed(String key) {
    _usedKeys[key] = DateTime.now();
  }

  /// Nettoie les clés plus anciennes que la durée de rétention
  void _cleanupOldKeys() {
    final now = DateTime.now();
    _usedKeys.removeWhere((key, timestamp) {
      return now.difference(timestamp) > _retentionDuration;
    });
  }

  /// Force le nettoyage de toutes les anciennes clés
  void cleanup() {
    _cleanupOldKeys();
  }

  /// Calcule un hash SHA256 des données de la requête
  String _computeHash(Map<String, dynamic> data) {
    // Trie les clés pour garantir un hash consistant
    final sortedData = SplayTreeMap<String, dynamic>.from(data);
    final jsonString = json.encode(sortedData);
    final bytes = utf8.encode(jsonString);
    final digest = sha256.convert(bytes);

    // Retourne les 12 premiers caractères du hash (suffisant pour l'unicité)
    return digest.toString().substring(0, 12);
  }

  /// Retourne le nombre de clés actuellement en cache
  int get cachedKeysCount => _usedKeys.length;

  /// Vide complètement le cache (utile pour les tests)
  void clear() {
    _usedKeys.clear();
  }
}
