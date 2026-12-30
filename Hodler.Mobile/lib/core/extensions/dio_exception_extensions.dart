import 'package:dio/dio.dart';
import 'package:hodler/features/auth/domain/auth_error_keys.dart';

extension GetDioErrorMessage on DioException {
  /// A plain-text reason from a 400 response, when the server supplied one.
  ///
  /// Handles both `BadRequest("...")` (a JSON/plain string) and ASP.NET's
  /// automatic model-validation ProblemDetails (`{"errors": {...}}`).
  String? get badRequestMessage {
    if (response?.statusCode != 400) {
      return null;
    }
    final data = response?.data;
    if (data is String) {
      final text = data.trim();
      return text.isEmpty ? null : text;
    }
    if (data is Map) {
      final errors = data['errors'] ?? data['Errors'];
      if (errors is Map) {
        for (final value in errors.values) {
          if (value is List) {
            for (final entry in value) {
              if (entry is String && entry.trim().isNotEmpty) {
                return entry.trim();
              }
            }
          } else if (value is String && value.trim().isNotEmpty) {
            return value.trim();
          }
        }
      }
      final title = data['title'] ?? data['Title'];
      if (title is String && title.trim().isNotEmpty) {
        return title.trim();
      }
    }
    return null;
  }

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
