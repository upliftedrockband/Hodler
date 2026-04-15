import 'package:dio/dio.dart';

extension GetDioErrorMessage on DioException {
  String getDioErrorMessage() {
    if (response?.data is String && response?.data.isNotEmpty) {
      return response?.data;
    }

    final data = response?.data;

    if (data is Map<String, dynamic>) {
      // Validation errors format: { "errors": { "field": ["msg"] } }
      final errors = data['errors'] as Map<String, dynamic>?;
      if (errors != null) {
        final errorMessages = <String>[];
        errors.forEach((key, value) {
          if (value is List) {
            errorMessages.addAll(value.cast<String>());
          }
        });
        if (errorMessages.isNotEmpty) return errorMessages.join('\n');
      }

      // RFC 9110 Problem Details format: { "detail": "...", "title": "..." }
      final detail = data['detail'] as String?;
      if (detail != null && detail.isNotEmpty) return detail;

      final title = data['title'] as String?;
      if (title != null && title.isNotEmpty) return title;
    }

    switch (type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Request timeout. Please check your internet connection and try again.';

      case DioExceptionType.badResponse:
        if (response?.statusCode == 401) {
          return 'Unauthorized. Please check your credentials and try again.';
        } else if (response?.statusCode == 404) {
          return 'Resource not found. Please try again later.';
        } else {
          return 'An error occurred. Please try again.';
        }

      case DioExceptionType.cancel:
        return 'Request was cancelled. Please try again.';

      case DioExceptionType.unknown:
        return 'An unexpected error occurred. Please check your internet connection and try again.';

      default:
        return 'An unexpected error occurred. Please try again.';
    }
  }
}
