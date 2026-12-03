import 'package:dio/dio.dart';
import 'package:hodler/features/auth/domain/auth_error_keys.dart';

extension GetDioErrorMessage on DioException {
  /// Returns a stable authentication error key.
  ///
  /// The caller passes a flow-specific fallback (for example login vs.
  /// registration). The UI maps the key to localized text with
  /// `localizedAuthError`.
  String getDioErrorMessage({String fallback = AuthErrorKeys.unexpected}) {
    final status = response?.statusCode;
    if (status == 401) {
      return AuthErrorKeys.invalidCredentials;
    }
    if (status == 404) {
      return AuthErrorKeys.notFound;
    }
    if (status == 429) {
      return AuthErrorKeys.tooManyAttempts;
    }
    if (status == 502 || status == 503 || status == 504) {
      return AuthErrorKeys.serverUnavailable;
    }

    switch (type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AuthErrorKeys.timeout;
      case DioExceptionType.connectionError:
        return AuthErrorKeys.connection;
      case DioExceptionType.cancel:
        return AuthErrorKeys.cancelled;
      case DioExceptionType.badResponse:
        return fallback;
      case DioExceptionType.unknown:
        return AuthErrorKeys.unexpected;
      default:
        return fallback;
    }
  }
}
