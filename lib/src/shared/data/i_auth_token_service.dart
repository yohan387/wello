abstract class IAuthTokenService {
  /// Récupère l'access token actuel (sans vérification d'expiration)
  Future<String> getAccessToken();

  /// Récupère le refresh token
  Future<String?> getRefreshToken();

  /// Met à jour uniquement l'access token
  Future<void> updateAccessToken(String newAccessToken);

  /// Rafraîchit les tokens via l'API
  /// Retourne true si le refresh a réussi, false sinon
  Future<bool> refreshTokens();

  /// Sauvegarde les deux tokens
  Future<void> saveTokens(String accessToken, String refreshToken);

  /// Supprime tous les tokens
  Future<void> clearTokens();
}
