import 'package:dio/dio.dart';
import 'package:hodler/core/services/token_storage_service.dart';
import 'package:hodler/features/auth/application/auth_bloc.dart';
import 'package:hodler/features/auth/application/auth_event.dart';
import 'package:hodler/features/auth/application/auth_state.dart';

class AuthInterceptor extends Interceptor {
  final TokenStorageService tokenStorage;
  AuthBloc? authBloc;

  /// Paths that should never trigger an automatic logout on 401.
  static const _authPaths = {
    '/api/auth/login',
    '/api/auth/logout',
    '/api/auth/register',
    // A rejected TOTP/recovery code is a normal verification failure, not an
    // expired session; it must not trigger an automatic logout.
    '/api/auth/2fa',
  };

  AuthInterceptor({required this.tokenStorage});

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
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      final path = err.requestOptions.path.toLowerCase();
      final isAuthPath = _authPaths.any((p) => path.contains(p));
      final alreadyLoggedOut =
          authBloc?.state is AuthUnauthenticated ||
          authBloc?.state is AuthInitial;

      if (!isAuthPath && !alreadyLoggedOut) {
        authBloc?.add(LogoutEvent());
      }
    }
    return handler.next(err);
  }
}
