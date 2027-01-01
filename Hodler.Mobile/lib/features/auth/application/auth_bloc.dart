import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/extensions/dio_exception_extensions.dart';
import 'package:hodler/core/services/biometric/biometric_service.dart';
import 'package:hodler/core/services/token_storage_service.dart';
import 'package:hodler/core/utils/account_key.dart';
import 'package:hodler/core/utils/token_parser.dart';
import 'package:hodler/features/auth/data/two_factor_service.dart';
import 'package:hodler/features/auth/domain/auth_error_keys.dart';
import 'package:hodler/features/auth/domain/two_factor.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final Dio _dio;
  final TokenStorageService? _tokenStorage;
  final BiometricService? _biometricService;
  final TwoFactorService? _twoFactorService;
  Completer<bool>? _refreshCompleter;
  static const _tokenRefreshThresholdSeconds = 60;

  AuthBloc(
    this._dio,
    this._tokenStorage, [
    this._biometricService,
    this._twoFactorService,
  ]) : super(AuthInitial()) {
    on<LoginEvent>(_onLoginEvent);
    on<RegisterEvent>(_onRegisterEvent);
    on<CheckAuthEvent>(_onCheckAuthEvent);
    on<RefreshTokenEvent>(_onRefreshTokenEvent);
    on<LogoutEvent>(_onLogoutEvent);
    on<VerifyTwoFactorCode>(_onVerifyTwoFactorCode);
    on<CancelTwoFactor>(_onCancelTwoFactor);
    on<CompletePasswordChange>(_onCompletePasswordChange);
    on<CancelPasswordChange>(_onCancelPasswordChange);
  }

  Future<void> _onLoginEvent(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthSubmitting());
    try {
      final response = await _dio.post(
        '/api/Auth/login',
        data: {"email": event.email, "password": event.password},
      );
      if (response.statusCode == 200) {
        return await _emitAuthResult(response.data, event.email, emit);
      }
      return emit(AuthError(message: AuthErrorKeys.loginFailed));
    } on DioException catch (dioError) {
      emit(
        AuthError(
          message: dioError.getDioErrorMessage(
            fallback: AuthErrorKeys.loginFailed,
          ),
        ),
      );
    } on Exception {
      emit(AuthError(message: AuthErrorKeys.unexpected));
    }
  }

  Future<void> _onRegisterEvent(
    RegisterEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthSubmitting());
    try {
      final response = await _dio.post(
        '/api/Auth/register',
        data: {
          "email": event.email,
          "password": event.password,
          "confirmPassword": event.password,
        },
      );
      if (response.statusCode == 200) {
        return emit(AuthUserCreated());
      }
      emit(AuthError(message: AuthErrorKeys.registrationFailed));
    } on DioException catch (dioError) {
      emit(
        AuthError(
          message: dioError.getDioErrorMessage(
            fallback: AuthErrorKeys.registrationFailed,
          ),
          serverMessage: dioError.badRequestMessage,
        ),
      );
    } on Exception {
      emit(AuthError(message: AuthErrorKeys.unexpected));
    }
  }

  Future<void> _onCheckAuthEvent(
    CheckAuthEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final token = await _tokenStorage?.getAccessToken();
      if (token == null || token.isEmpty) {
        return emit(AuthUnauthenticated());
      }
      if (await _shouldRefreshToken()) {
        final refreshed = await _refreshTokenInternal();
        if (!refreshed) {
          return emit(AuthUnauthenticated());
        }
      }
      final response = await _dio.get('/api/UserSettings/accountSettings');
      if (response.statusCode == 200) {
        final data = response.data;
        final email = data is Map ? data['email'] as String? : null;
        return emit(
          AuthAuthenticated(
            accountKey:
                accountKeyFromAccessToken(token) ?? accountKeyFromEmail(email),
            restored: true,
          ),
        );
      }
      return emit(AuthUnauthenticated());
    } on Exception {
      return emit(AuthUnauthenticated());
    }
  }

  Future<void> _onRefreshTokenEvent(
    RefreshTokenEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final refreshed = await _refreshTokenInternal();
      if (!refreshed) {
        return emit(AuthUnauthenticated());
      }
    } on Exception {
      return emit(AuthUnauthenticated());
    }
  }

  Future<void> _onLogoutEvent(
    LogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    final currentState = state;
    final accountKey =
        (currentState is AuthAuthenticated ? currentState.accountKey : null) ??
        accountKeyFromAccessToken(await _tokenStorage?.getAccessToken());

    try {
      await _dio.post('/api/Auth/logout');
    } catch (_) {}
    try {
      if (accountKey != null && accountKey.isNotEmpty) {
        await _biometricService?.disable(accountKey);
      }
    } catch (_) {
      // Local cleanup must never block logout.
    }
    try {
      await _tokenStorage?.clearTokens();
    } catch (_) {}
    emit(AuthUnauthenticated());
  }

  Future<void> _onVerifyTwoFactorCode(
    VerifyTwoFactorCode event,
    Emitter<AuthState> emit,
  ) async {
    final current = state;
    if (current is! AuthTwoFactorState) {
      return;
    }

    final service = _twoFactorService;
    if (service == null) {
      emit(
        AuthTwoFactorError(
          token: current.token,
          email: current.email,
          methods: current.methods,
          messageKey: TwoFactorErrorKeys.generic,
        ),
      );
      return;
    }

    emit(
      AuthTwoFactorVerifying(
        token: current.token,
        email: current.email,
        methods: current.methods,
      ),
    );

    final result = await service.verifyCode(
      token: current.token,
      code: event.code,
      method: event.method,
    );

    final tokens = result.fold<IssuedTokens?>((value) => value, (_) => null);
    if (tokens != null) {
      try {
        await _tokenStorage?.saveTokens(
          accessToken: tokens.accessToken,
          refreshToken: tokens.refreshToken,
        );
      } catch (_) {}
      final storedToken = await _tokenStorage?.getAccessToken();
      emit(
        AuthAuthenticated(
          accountKey:
              accountKeyFromAccessToken(storedToken ?? tokens.accessToken) ??
              accountKeyFromEmail(current.email),
        ),
      );
      return;
    }

    final messageKey = result.fold<String>(
      (_) => TwoFactorErrorKeys.generic,
      (value) => value,
    );
    emit(
      AuthTwoFactorError(
        token: current.token,
        email: current.email,
        methods: current.methods,
        messageKey: messageKey,
      ),
    );
  }

  Future<void> _onCancelTwoFactor(
    CancelTwoFactor event,
    Emitter<AuthState> emit,
  ) async {
    await _clearStoredTokensSafely();
    emit(AuthUnauthenticated());
  }

  /// Applies an `AuthResult` from `/api/Auth/login` or
  /// `/api/Auth/password/complete`: a password change, a two-factor challenge
  /// or an authenticated session.
  Future<void> _emitAuthResult(
    dynamic data,
    String? email,
    Emitter<AuthState> emit,
  ) async {
    final status = twoFactorReadString(data, const ['status', 'Status']);

    if (status == passwordChangeRequiredStatus) {
      final changeToken = twoFactorReadString(data, const [
        'passwordChangeToken',
        'PasswordChangeToken',
      ]);
      // No session exists until the new password is saved; never keep an
      // older session's tokens around while the change is pending.
      await _clearStoredTokensSafely();
      if (changeToken == null) {
        return emit(
          AuthError(message: AuthErrorKeys.passwordChangeStartFailed),
        );
      }
      return emit(AuthPasswordChangeRequired(token: changeToken, email: email));
    }

    final challengeToken = twoFactorReadString(data, const [
      'twoFactorToken',
      'TwoFactorToken',
    ]);
    if (challengeToken != null || status == 'twoFactorRequired') {
      if (challengeToken == null) {
        return emit(AuthError(message: AuthErrorKeys.twoFactorStartFailed));
      }
      // A password login starts a new session; never carry an older
      // session's tokens into the challenge.
      await _clearStoredTokensSafely();
      return emit(
        AuthTwoFactorRequired(
          token: challengeToken,
          email: email,
          methods: twoFactorReadMethods(data),
        ),
      );
    }

    await _saveTokensFromResponse(data);
    final token = await _tokenStorage?.getAccessToken();
    emit(
      AuthAuthenticated(
        accountKey:
            accountKeyFromAccessToken(token) ?? accountKeyFromEmail(email),
      ),
    );
  }

  /// `AuthResult.status` for an account that must replace a temporary
  /// password before it gets a session.
  static const passwordChangeRequiredStatus = 'passwordChangeRequired';

  static const passwordCompletePath = '/api/Auth/password/complete';

  Future<void> _onCompletePasswordChange(
    CompletePasswordChange event,
    Emitter<AuthState> emit,
  ) async {
    final current = state;
    if (current is! AuthPasswordChangeState ||
        current is AuthPasswordChangeSubmitting) {
      return;
    }

    emit(
      AuthPasswordChangeSubmitting(token: current.token, email: current.email),
    );
    try {
      final response = await _dio.post(
        passwordCompletePath,
        data: {
          'passwordChangeToken': current.token,
          'newPassword': event.newPassword,
        },
      );
      if (response.statusCode == 200) {
        return await _emitAuthResult(response.data, current.email, emit);
      }
      emit(
        AuthPasswordChangeError(
          token: current.token,
          email: current.email,
          messageKey: AuthErrorKeys.passwordChangeFailed,
        ),
      );
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 401) {
        // The change token lives ten minutes; once it is gone the user has to
        // sign in with the temporary password again.
        await _clearStoredTokensSafely();
        return emit(AuthError(message: AuthErrorKeys.passwordChangeExpired));
      }
      final serverMessage = error.badRequestMessage;
      emit(
        AuthPasswordChangeError(
          token: current.token,
          email: current.email,
          serverMessage: serverMessage,
          messageKey: error.getDioErrorMessage(
            fallback: AuthErrorKeys.passwordChangeFailed,
          ),
        ),
      );
    } on Exception {
      emit(
        AuthPasswordChangeError(
          token: current.token,
          email: current.email,
          messageKey: AuthErrorKeys.unexpected,
        ),
      );
    }
  }

  Future<void> _onCancelPasswordChange(
    CancelPasswordChange event,
    Emitter<AuthState> emit,
  ) async {
    await _clearStoredTokensSafely();
    emit(AuthUnauthenticated());
  }

  Future<void> _clearStoredTokensSafely() async {
    try {
      await _tokenStorage?.clearTokens();
    } catch (_) {}
  }

  Future<void> _saveTokensFromResponse(dynamic data) async {
    if (_tokenStorage == null) return;
    final tokens = TokenParser.parseTokensFromResponse(data);
    final accessToken = tokens['accessToken'];
    final refreshToken = tokens['refreshToken'];
    if (accessToken != null && accessToken.isNotEmpty) {
      await _tokenStorage.saveTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
    }
  }

  Future<bool> _shouldRefreshToken() async {
    final token = await _tokenStorage?.getAccessToken();
    if (token == null || token.isEmpty) {
      return false;
    }
    try {
      final expirationDate = JwtDecoder.getExpirationDate(token);
      final now = DateTime.now();
      final difference = expirationDate.difference(now);
      return difference.inSeconds < _tokenRefreshThresholdSeconds;
    } catch (e) {
      return false;
    }
  }

  /// Refreshes the access token, sharing one in-flight refresh between
  /// callers. Used by [AuthInterceptor] to retry an expired request.
  Future<bool> refreshAccessToken() => _refreshTokenInternal();

  Future<bool> _refreshTokenInternal() async {
    final currentCompleter = _refreshCompleter;
    if (currentCompleter != null && !currentCompleter.isCompleted) {
      return await currentCompleter.future;
    }
    final newCompleter = Completer<bool>();
    _refreshCompleter = newCompleter;
    try {
      final refreshToken = await _tokenStorage?.getRefreshToken();
      final accessToken = await _tokenStorage?.getAccessToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        _safeCompleteRefresh(newCompleter, false);
        return false;
      }
      final response = await _dio.post(
        '/api/Auth/refresh',
        data: {"refreshToken": refreshToken, "accessToken": accessToken},
      );
      if (response.statusCode == 200) {
        await _saveTokensFromResponse(response.data);
        _safeCompleteRefresh(newCompleter, true);
        return true;
      }
      _safeCompleteRefresh(newCompleter, false);
      return false;
    } catch (e) {
      _safeCompleteRefresh(newCompleter, false);
      return false;
    }
  }

  void _safeCompleteRefresh(Completer<bool> completer, bool value) {
    if (!completer.isCompleted) {
      completer.complete(value);
    }
  }
}
