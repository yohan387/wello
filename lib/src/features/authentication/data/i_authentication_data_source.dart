import 'package:welloo_sdk/src/shared/entities/client.dart';

abstract class IAuthenticationDataSource {
  Future<Client> getUserInfo(String accessToken);
}
