import 'package:task/core/imports/packages_imports.dart';
import 'package:task/core/utils/utils.dart';

class ApiFailure extends Failure {
  final bool isRetryable;
  final int? statusCode;
  final String errorCode;

  const ApiFailure(
    super.message, {
    this.isRetryable = false,
    this.statusCode,
    required this.errorCode,
    super.error,
  });

  @override
  List<Object?> get props =>
      [...super.props, isRetryable, statusCode, errorCode];
}

enum MockNetworkScenario {
  success,
  timeout,
  offline,
  malformedJson,
  unauthorized401,
  rateLimited429,
}

class MockApiClient {
  MockNetworkScenario currentScenario = MockNetworkScenario.success;
  Duration simulatedDelay = const Duration(milliseconds: 500);

  MockApiClient();

  FutureEither<T> request<T>({
    required T Function(Map<String, dynamic> data) parser,
    required Map<String, dynamic> rawSuccessData,
  }) async {
    if (simulatedDelay.inMilliseconds > 0) {
      await Future<void>.delayed(simulatedDelay);
    }

    switch (currentScenario) {
      case MockNetworkScenario.success:
        try {
          return right<Failure, T>(parser(rawSuccessData));
        } catch (e) {
          return left<Failure, T>(const ApiFailure(
            'Failed to parse success data locally',
            errorCode: 'parsing_error',
            isRetryable: false,
          ));
        }
      case MockNetworkScenario.timeout:
        return left<Failure, T>(const ApiFailure(
          'Connection timed out',
          errorCode: 'timeout',
          statusCode: 408,
          isRetryable: true,
        ));
      case MockNetworkScenario.offline:
        return left<Failure, T>(const ApiFailure(
          'No internet connection available',
          errorCode: 'offline',
          isRetryable: true,
        ));
      case MockNetworkScenario.malformedJson:
        return left<Failure, T>(const ApiFailure(
          'Received malformed response from server',
          errorCode: 'malformed_json',
          isRetryable: false,
        ));
      case MockNetworkScenario.unauthorized401:
        return left<Failure, T>(const ApiFailure(
          'Unauthorized access. Please log in again.',
          errorCode: 'unauthorized',
          statusCode: 401,
          isRetryable: false,
        ));
      case MockNetworkScenario.rateLimited429:
        return left<Failure, T>(const ApiFailure(
          'Too many requests. Please try again later.',
          errorCode: 'rate_limited',
          statusCode: 429,
          isRetryable: true,
        ));
    }
  }
}
