import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/extensions/dio_exception_extensions.dart';
import 'package:hodler/features/auth/domain/auth_error_keys.dart';

void main() {
  RequestOptions request() => RequestOptions(path: '/api/Auth/login');

  test('connection errors map to the unreachable-server key', () {
    final error = DioException(
      requestOptions: request(),
      type: DioExceptionType.connectionError,
      message: 'The XMLHttpRequest onError callback was called.',
    );

    expect(error.getDioErrorMessage(), AuthErrorKeys.connection);
  });

  test('timeouts map to the timeout key', () {
    final error = DioException(
      requestOptions: request(),
      type: DioExceptionType.connectionTimeout,
    );

    expect(error.getDioErrorMessage(), AuthErrorKeys.timeout);
  });

  test('503 responses map to the unavailable-server key', () {
    final options = request();
    final error = DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: options, statusCode: 503),
    );

    expect(error.getDioErrorMessage(), AuthErrorKeys.serverUnavailable);
  });

  test('401 responses map to the invalid-credentials key', () {
    final options = request();
    final error = DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: options, statusCode: 401),
    );

    expect(error.getDioErrorMessage(), AuthErrorKeys.invalidCredentials);
  });

  test('the caller controls the fallback for other responses', () {
    final options = request();
    final error = DioException(
      requestOptions: options,
      type: DioExceptionType.badResponse,
      response: Response(requestOptions: options, statusCode: 400),
    );

    expect(
      error.getDioErrorMessage(fallback: AuthErrorKeys.registrationFailed),
      AuthErrorKeys.registrationFailed,
    );
  });
}
