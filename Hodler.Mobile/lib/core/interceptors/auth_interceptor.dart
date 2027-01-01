import 'package:dio/dio.dart';
import 'package:hodler/core/services/token_storage_service.dart';
import 'package:hodler/features/auth/application/auth_bloc.dart';
import 'package:hodler/features/auth/application/auth_event.dart';
import 'package:hodler/features/auth/application/auth_state.dart';

/// Paths that should never trigger an automatic logout on 401.
const _authPaths = {
  '/api/auth/login',
  '/api/auth/logout',
  '/api/auth/register',
  // A rejected TOTP/recovery code is a normal verification failure, not an
  // expired session; it must not trigger an automatic logout.
  '/api/auth/2fa',
  // An expired password change token is handled by the change screen itself.
  '/api/auth/password/complete',
  // A failed refresh is handled by the caller that awaited it.
  '/api/auth/refresh',
};

/// Routes whose 401 means "wrong password or code", not an expired session.
/// Matched exactly, because `/api/usersettings/account` is also the prefix of
/// `/api/usersettings/accountsettings`, which must keep logging out.
const _credentialCheckPaths = {
  // Deleting the account re-checks the password and two-factor code.
  '/api/usersettings/account',
};

/// Whether a 401 response should end the local session.
///
/// Background requests made before tokens exist (for example the connectivity
/// ping during a 2FA challenge) must not cancel the sign-in flow. Only a
/// request that actually carried credentials can prove the session is invalid.
bool shouldLogoutOnUnauthorized({
  required String path,
  required AuthState? state,
  required bool hadCredentials,
}) {
  final lowerPath = path.toLowerCase();
  if (_authPaths.any((p) => lowerPath.contains(p))) {
    return false;
  }
  final route = Uri.tryParse(lowerPath)?.path ?? lowerPath;
  if (_credentialCheckPaths.any(route.endsWith)) {
    return false;
  }
  if (state is AuthUnauthenticated || state is AuthInitial) {
    return false;
  }
  if (state is AuthTwoFactorState || state is AuthPasswordChangeState) {
    return false;
  }
  return hadCredentials;
}

const _retriedKey = 'hodler.auth.retried';

class AuthInterceptor extends Interceptor {
  final TokenStorageService tokenStorage;
  final Dio? dio;
  AuthBloc? authBloc;
  Future<TokenRefreshResult>? _refreshInFlight;

  AuthInterceptor({required this.tokenStorage, this.dio});

  void setAuthBloc(AuthBloc bloc) {
    authBloc = bloc;
  }

  /// Refreshes the access token once for every concurrent 401.
  Future<TokenRefreshResult> _refreshAccessToken(AuthBloc bloc) {
    final pending = _refreshInFlight;
    if (pending != null) return pending;
    final future = bloc.refreshAccessToken();
    _refreshInFlight = future;
    return future.whenComplete(() {
      if (identical(_refreshInFlight, future)) {
        _refreshInFlight = null;
      }
    });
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
    final bloc = authBloc;
    final options = err.requestOptions;
    if (bloc == null ||
        err.response?.statusCode != 401 ||
        !shouldLogoutOnUnauthorized(
          path: options.path,
          state: bloc.state,
          hadCredentials: options.headers.containsKey('Authorization'),
        )) {
      return handler.next(err);
    }

    if (options.extra[_retriedKey] == true) {
      bloc.add(LogoutEvent());
      return handler.next(err);
    }

    final refresh = await _refreshAccessToken(bloc);
    if (refresh.outcome == TokenRefreshOutcome.unreachable) {
      // A network failure is not proof that the session is invalid; keep the
      // stored tokens so the next request can retry the refresh.
      return handler.next(err);
    }
    final token = refresh.outcome == TokenRefreshOutcome.success
        ? await tokenStorage.getAccessToken()
        : null;
    final client = dio;
    if (refresh.outcome != TokenRefreshOutcome.success ||
        token == null ||
        token.isEmpty ||
        client == null) {
      bloc.add(LogoutEvent());
      return handler.next(err);
    }

    options.headers['Authorization'] = 'Bearer $token';
    options.extra[_retriedKey] = true;
    try {
      final response = await client.fetch(options);
      return handler.resolve(response);
    } on DioException catch (retryError) {
      return handler.next(retryError);
    }
  }
}
