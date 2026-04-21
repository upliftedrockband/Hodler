import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/extensions/dio_exception_extensions.dart';
import 'package:hodler/core/services/token_storage_service.dart';
import 'package:hodler/core/utils/token_parser.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final Dio _dio;

  /// Stores / retrieves the access token on both web and mobile.
  /// Web:    flutter_secure_storage → encrypted localStorage.
  /// Mobile: flutter_secure_storage → platform keychain/keystore.
  final TokenStorageService? _tokenStorage;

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
      final refreshToken = await _tokenStorage?.getRefreshToken();
      final accessToken = await _tokenStorage?.getAccessToken();

      if (refreshToken == null || refreshToken.isEmpty) {
        return emit(AuthUnauthenticated());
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
        return emit(AuthAuthenticated());
      }
      return emit(AuthUnauthenticated());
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
}
