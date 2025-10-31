import 'dart:developer';
import 'dart:math' as math;
import 'package:welloo_sdk/src/shared/network/api_response.dart';
import 'package:welloo_sdk/src/shared/errors/error.dart';

class MockApiClient {
  final math.Random _random = math.Random();
  final double _failureRate;
  final int _minDelaySeconds;
  final int _maxDelaySeconds;

  MockApiClient({
    double failureRate = 0.2,
    int minDelaySeconds = 1,
    int maxDelaySeconds = 3,
  })  : _failureRate = failureRate,
        _minDelaySeconds = minDelaySeconds,
        _maxDelaySeconds = maxDelaySeconds;

  // ========== Mock HTTP Methods ==========

  Future<ApiResponse> post({
    required String url,
    required Map<String, String> headers,
    required Map<String, dynamic> body,
    Duration? timeout,
    String? context,
  }) async {
    return _simulateApiCall(
      method: 'POST',
      url: url,
      body: body,
      context: context,
    );
  }

  Future<ApiResponse> get({
    required String url,
    required Map<String, String> headers,
    Duration? timeout,
    String? context,
  }) async {
    return _simulateApiCall(
      method: 'GET',
      url: url,
      context: context,
    );
  }

  Future<ApiResponse> put({
    required String url,
    required Map<String, String> headers,
    required Map<String, dynamic> body,
    Duration? timeout,
    String? context,
  }) async {
    return _simulateApiCall(
      method: 'PUT',
      url: url,
      body: body,
      context: context,
    );
  }

  Future<ApiResponse> delete({
    required String url,
    required Map<String, String> headers,
    Duration? timeout,
    String? context,
  }) async {
    return _simulateApiCall(
      method: 'DELETE',
      url: url,
      context: context,
    );
  }

  // ========== Simulation Logic ==========

  Future<ApiResponse> _simulateApiCall({
    required String method,
    required String url,
    Map<String, dynamic>? body,
    String? context,
  }) async {
    final delaySeconds = _minDelaySeconds + _random.nextInt(_maxDelaySeconds - _minDelaySeconds + 1);

    log('MockApiClient: [$method] $url - Starting (delay: ${delaySeconds}s)');
    if (body != null) {
      log('MockApiClient: Request body: $body');
    }

    await Future.delayed(Duration(seconds: delaySeconds));

    final shouldFail = _random.nextDouble() < _failureRate;

    if (shouldFail) {
      log('MockApiClient: [$method] $url - FAILED after ${delaySeconds}s');
      throw ApiException(
        message: 'Mock API Error',
        description: 'Simulated failure: Insufficient balance or network error',
        statusCode: 400,
      );
    }

    final mockData = _generateMockResponse(url, body);
    log('MockApiClient: [$method] $url - SUCCESS after ${delaySeconds}s');
    log('MockApiClient: Response: $mockData');

    return ApiResponse(
      statusCode: 200,
      data: mockData,
      headers: {'content-type': 'application/json'},
    );
  }

  // ========== Mock Response Generation ==========

  Map<String, dynamic> _generateMockResponse(String url, Map<String, dynamic>? body) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final transactionId = 'mock-tx-$timestamp-${_random.nextInt(9999)}';

    if (url.contains('/transfer')) {
      return {
        'reference': transactionId,
        'status': 'pending',
        'message': 'Transfer initiated successfully',
      };
    }

    if (url.contains('/deposit')) {
      return {
        'reference': transactionId,
        'status': 'pending',
        'message': 'Deposit initiated successfully',
        'payload': {
          'launch_url': 'https://mock-payment-gateway.com/pay/$transactionId',
        },
      };
    }

    if (url.contains('/withdrawal')) {
      return {
        'reference': transactionId,
        'status': 'pending',
        'message': 'Withdrawal initiated successfully',
      };
    }

    if (url.contains('/payment')) {
      return {
        'reference': transactionId,
        'status': 'pending',
        'message': 'Payment initiated successfully',
      };
    }

    return {
      'reference': transactionId,
      'status': 'success',
      'message': 'Operation completed successfully',
    };
  }
}
