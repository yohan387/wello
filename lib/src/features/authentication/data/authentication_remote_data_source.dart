import 'dart:developer';
import 'package:welloo_sdk/src/shared/errors/app_exceptions.dart';
import 'package:welloo_sdk/src/features/authentication/data/i_authentication_data_source.dart';
import 'package:welloo_sdk/src/shared/entities/client.dart';
import 'package:welloo_sdk/src/shared/network/api_client.dart';

class AuthenticationRemoteDataSource implements IAuthenticationDataSource {
  static const String _baseUrl = 'https://api-main-dev.finapay.net';

  final ApiClient _apiClient;

  AuthenticationRemoteDataSource({required ApiClient apiClient})
    : _apiClient = apiClient;

  @override
  Future<Client> getUserInfo(String accessToken) async {
    try {
      log('AuthenticationRemoteDataSource: Fetching user info');

      final url = '$_baseUrl/api/user/me';
      final response = await _apiClient.get(
        url: url,
        headers: {'Authorization': 'Bearer $accessToken'},
        context: 'getUserInfo',
      );

      final client = Client.fromJson(response.data);
      log(
        'AuthenticationRemoteDataSource: User info retrieved (${client.fullName})',
      );

      return client;
    } catch (e, stackTrace) {
      log('AuthenticationRemoteDataSource: Error fetching user info: $e');
      throw ServerException(
        message: 'Erreur lors de la récupération des informations utilisateur',
        error: e,
        stackTrace: stackTrace,
        context: 'AuthenticationRemoteDataSource.getUserInfo',
      );
    }
  }
}
