import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/extensions/dio_exception_extensions.dart';
import 'package:hodler/core/services/token_storage_service.dart';
import 'package:hodler/core/utils/token_parser.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final Dio _dio;

  /// Stores / retrieves the access token on both web and mobile.
  /// Web:    flutter_secure_storage → encrypted localStorage.
  /// Mobile: flutter_secure_storage → platform keychain/keystore.
  final TokenStorageService? _tokenStorage;

  // Synchronization for refresh operations to prevent concurrent refresh calls
  Completer<bool>? _refreshCompleter;

  AuthBloc(this._dio, this._tokenStorage) : super(AuthInitial()) {
    on<LoginEvent>(_onLoginEvent);
    on<RegisterEvent>(_onRegisterEvent);
    on<CheckAuthEvent>(_onCheckAuthEvent);
    on<RefreshTokenEvent>(_onRefreshTokenEvent);
    on<LogoutEvent>(_onLogoutEvent);
  }

  Future<void> _onLoginEvent(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await _dio.post(
        '/api/Auth/login',
        data: {"email": event.email, "password": event.password},
      );

      if (response.statusCode == 200) {
        await _saveTokensFromResponse(response.data);
        return emit(AuthAuthenticated());
      }

      return emit(AuthError(
          message:
              'Login failed. Please check your credentials and try again.'));
    } on DioException catch (dioError) {
      emit(AuthError(message: dioError.getDioErrorMessage()));
    } on Exception catch (e) {
      debugPrint('Login error: $e');
      emit(AuthError(
          message: 'An unexpected error occurred. Please try again.'));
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
      emit(AuthError(
          message: 'An unexpected error occurred. Please try again.'));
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

      // Check if token needs refresh before validating
      if (await _shouldRefreshToken()) {
        debugPrint('Token expiring soon, refreshing before check...');
        final refreshed = await _refreshTokenInternal();
        if (!refreshed) {
          return emit(AuthUnauthenticated());
        }
      }

      final response = await _dio.get('/api/UserSettings/accountSettings');
      if (response.statusCode == 200) {
        return emit(AuthAuthenticated());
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
      // Keep current state if refresh succeeded
    } on Exception catch (e) {
      debugPrint('Token refresh error: $e');
      return emit(AuthUnauthenticated());
    }
  }

  Future<void> _onLogoutEvent(
    LogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      try {
        await _dio.post('/api/Auth/logout');
      } catch (_) {
        // Best-effort – don't block local logout if the server is unreachable.
      }

      await _tokenStorage?.clearTokens();

      emit(AuthUnauthenticated());
    } on Exception catch (e) {
      debugPrint('Logout error: $e');
      emit(AuthError(message: 'Failed to log out. Please try again.'));
    }
  }

  /// Parses `accessToken` / `refreshToken` from the login response body
  /// and persists them via [_tokenStorage].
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

  /// Checks if the access token is expired or will expire soon (within 1 minute).
  Future<bool> _shouldRefreshToken() async {
    final token = await _tokenStorage?.getAccessToken();
    if (token == null || token.isEmpty) {
      return false;
    }

    try {
      // Check if token is expired or will expire in the next 60 seconds
      final isExpired = JwtDecoder.isExpired(token);
      if (isExpired) {
        return true;
      }

      // Get expiration date and check if within 60 seconds
      final expirationDate = JwtDecoder.getExpirationDate(token);
      final now = DateTime.now();
      final difference = expirationDate.difference(now);

      // Refresh if token expires within 60 seconds
      return difference.inSeconds < 60;
    } catch (e) {
      debugPrint('Error checking token expiration: $e');
      return false;
    }
  }

  /// Internal method to refresh token with concurrency control.
  /// Returns true if successful, false otherwise.
  Future<bool> _refreshTokenInternal() async {
    // If refresh is already in progress, wait for it
    if (_refreshCompleter != null && !_refreshCompleter!.isCompleted) {
      debugPrint('Refresh already in progress, waiting...');
      return await _refreshCompleter!.future;
    }

    // Create a new completer and start refresh operation
    _refreshCompleter = Completer<bool>();

    try {
      final refreshToken = await _tokenStorage?.getRefreshToken();
      final accessToken = await _tokenStorage?.getAccessToken();

      if (refreshToken == null ||
          refreshToken.isEmpty ||
          accessToken == null ||
          accessToken.isEmpty) {
        debugPrint('No refresh token available');
        _refreshCompleter!.complete(false);
        return false;
      }

      final response = await _dio.post(
        '/api/Auth/refresh',
        data: {
          "refreshToken": refreshToken,
          "accessToken": accessToken,
        },
      );

      if (response.statusCode == 200) {
        await _saveTokensFromResponse(response.data);
        debugPrint('Token refreshed successfully');
        _refreshCompleter!.complete(true);
        return true;
      }

      debugPrint('Token refresh failed with status: ${response.statusCode}');
      _refreshCompleter!.complete(false);
      return false;
    } catch (e) {
      debugPrint('Token refresh error: $e');
      _refreshCompleter!.complete(false);
      return false;
    }
  }
}
