import 'package:welloo_sdk/src/shared/network/api_client.dart';
import 'package:welloo_sdk/src/shared/network/api_response.dart';
import 'package:welloo_sdk/src/shared/network/mock/mock_api_client.dart';

class MockApiClientAdapter extends ApiClient {
  final MockApiClient _mockClient;

  MockApiClientAdapter({
    required MockApiClient mockClient,
    required super.httpClient,
  }) : _mockClient = mockClient;

  @override
  Future<ApiResponse> post({
    required String url,
    required Map<String, String> headers,
    required Map<String, dynamic> body,
    Duration? timeout,
    String? context,
    bool authenticated = false,
  }) async {
    return _mockClient.post(
      url: url,
      headers: headers,
      body: body,
      timeout: timeout,
      context: context,
    );
  }

  @override
  Future<ApiResponse> get({
    required String url,
    required Map<String, String> headers,
    Duration? timeout,
    String? context,
    bool authenticated = false,
  }) async {
    return _mockClient.get(
      url: url,
      headers: headers,
      timeout: timeout,
      context: context,
    );
  }

  @override
  Future<ApiResponse> put({
    required String url,
    required Map<String, String> headers,
    required Map<String, dynamic> body,
    Duration? timeout,
    String? context,
    bool authenticated = false,
  }) async {
    return _mockClient.put(
      url: url,
      headers: headers,
      body: body,
      timeout: timeout,
      context: context,
    );
  }

  @override
  Future<ApiResponse> delete({
    required String url,
    required Map<String, String> headers,
    Duration? timeout,
    String? context,
    bool authenticated = false,
  }) async {
    return _mockClient.delete(
      url: url,
      headers: headers,
      timeout: timeout,
      context: context,
    );
  }
}
