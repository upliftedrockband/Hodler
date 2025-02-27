import 'package:dio/dio.dart';

extension GetDioErrorMessage on DioException {
  String getDioErrorMessage() {
    final errors = (response?.data as Map<String, dynamic>?)?['errors']
        as Map<String, dynamic>?;

    if (errors != null) {
      final errorMessages = <String>[];

      errors.forEach((key, value) {
        if (value is List) {
          errorMessages.addAll(value.cast<String>());
        }
      });

      return errorMessages.join('\n');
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
