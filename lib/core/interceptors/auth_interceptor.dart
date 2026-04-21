import 'package:dio/dio.dart';
import 'package:hodler/core/services/token_storage_service.dart';
import 'package:hodler/features/auth/application/auth_bloc.dart';
import 'package:hodler/features/auth/application/auth_event.dart';

/// Simplified interceptor that adds auth headers and handles 401 errors.
/// Token refresh logic is handled by AuthBloc for better maintainability.
class AuthInterceptor extends Interceptor {
  final TokenStorageService tokenStorage;
  AuthBloc? authBloc;

  AuthInterceptor({
    required this.tokenStorage,
  });

  /// Call this after AuthBloc is created to enable automatic logout on auth failures.
  void setAuthBloc(AuthBloc bloc) {
    authBloc = bloc;
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await tokenStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    return handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      authBloc?.add(LogoutEvent());
    }

    return handler.next(err);
  }
}
