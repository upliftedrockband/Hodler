import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/extensions/dio_exception_extensions.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../environment.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final Dio _dio;
  final CookieJar? _cookieJar;

  AuthBloc(this._dio, this._cookieJar) : super(AuthInitial()) {
    on<LoginEvent>(_onLoginEvent);
    on<RegisterEvent>(_onRegisterEvent);
    on<CheckAuthEvent>(_onCheckAuthEvent);
    on<LogoutEvent>(_onLogoutEvent);
  }

  Future<void> _onLoginEvent(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await _dio.post(
        '${Environment.apiUrl}/login',
        data: {"email": event.email, "password": event.password},
      );

      if (response.statusCode == 200) {
        return emit(AuthAuthenticated());
      }
    } on DioException catch (dioError) {
      print('[Auth] Login failed - DioException: ${dioError.message}');
      emit(AuthError(message: dioError.getDioErrorMessage()));
    } on Exception catch (e) {
      print('[Auth] Login failed - Exception: $e');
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
        '${Environment.apiUrl}/register',
        data: {"email": event.email, "password": event.password},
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
      final userInfoResponse = await _dio.get(
        '${Environment.apiUrl}/manage/info',
      );

      if (userInfoResponse.statusCode == 200) {
        return emit(AuthAuthenticated());
      }

      return emit(AuthUnauthenticated());
    } on Exception {
      return emit(AuthUnauthenticated());
    }
  }

  Future<void> _onLogoutEvent(
    LogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      // Only delete cookies on mobile (web handles cookies automatically)
      if (!kIsWeb && _cookieJar != null) {
        await _cookieJar!.deleteAll();
      } else if (kIsWeb) {
        try {
          await _dio.post('${Environment.apiUrl}/logout');
        } catch (e) {
          print('[Auth] Logout endpoint error (may not exist): $e');
        }
      }
      emit(AuthUnauthenticated());
    } on Exception catch (e) {
      print('[Auth] Logout failed: $e');
      emit(AuthError(message: 'Failed to log out. Please try again.'));
    }
  }
}
