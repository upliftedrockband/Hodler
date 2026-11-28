import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/extensions/dio_exception_extensions.dart';
import 'package:hodler/core/services/biometric/biometric_service.dart';
import 'package:hodler/core/services/token_storage_service.dart';
import 'package:hodler/core/utils/account_key.dart';
import 'package:hodler/core/utils/token_parser.dart';
import 'package:hodler/features/auth/data/two_factor_service.dart';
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
  }

  Future<void> _onLoginEvent(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await _dio.post(
        '/api/Auth/login',
        data: {"email": event.email, "password": event.password},
      );
      if (response.statusCode == 200) {
        final data = response.data;
        final challengeToken = twoFactorReadString(data, const [
          'twoFactorToken',
          'TwoFactorToken',
        ]);
        final status = twoFactorReadString(data, const ['status', 'Status']);
        if (challengeToken != null || status == 'twoFactorRequired') {
          if (challengeToken == null) {
            return emit(
              AuthError(
                message:
                    'Two-factor authentication could not be started. Please try again.',
              ),
            );
          }
          // A password login starts a new session; never carry an older
          // session's tokens into the challenge.
          await _clearStoredTokensSafely();
          return emit(
            AuthTwoFactorRequired(
              token: challengeToken,
              email: event.email,
              methods: twoFactorReadMethods(data),
            ),
          );
        }

        await _saveTokensFromResponse(data);
        final token = await _tokenStorage?.getAccessToken();
        return emit(
          AuthAuthenticated(
            accountKey:
                accountKeyFromAccessToken(token) ??
                accountKeyFromEmail(event.email),
          ),
        );
      }
      return emit(
        AuthError(
          message: 'Login failed. Please check your credentials and try again.',
        ),
      );
    } on DioException catch (dioError) {
      emit(AuthError(message: dioError.getDioErrorMessage()));
    } on Exception {
      emit(
        AuthError(message: 'An unexpected error occurred. Please try again.'),
      );
    }
  }

  Future<void> _onRegisterEvent(
    RegisterEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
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
      emit(AuthError(message: 'Registration failed. Please try again.'));
    } on DioException catch (dioError) {
      emit(AuthError(message: dioError.getDioErrorMessage()));
    } on Exception {
      emit(
        AuthError(message: 'An unexpected error occurred. Please try again.'),
      );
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
