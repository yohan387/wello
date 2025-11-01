abstract class IAuthTokenService {
  Future<String> getValidAccessToken();

  Future<String?> getRefreshToken();

  Future<void> updateAccessToken(String newAccessToken);

  Future<void> saveTokens(String accessToken, String refreshToken);

  Future<void> clearTokens();
}
