import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/extensions/dio_exception_extensions.dart';
import '../../../environment.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import 'package:path_provider/path_provider.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final Dio _dio = Dio();
  late final PersistCookieJar _cookieJar;

  AuthBloc() : super(AuthInitial()) {
    _initializeCookieJar();

    on<LoginEvent>(_onLoginEvent);
    on<RegisterEvent>(_onRegisterEvent);
    on<CheckAuthEvent>(_onCheckAuthEvent);
    on<LogoutEvent>(_onLogoutEvent);
  }

  Future<void> _initializeCookieJar() async {
    final directory = await getApplicationDocumentsDirectory();
    _cookieJar = PersistCookieJar(
      storage: FileStorage('${directory.path}/cookies'),
    );
    _dio.interceptors.add(CookieManager(_cookieJar));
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
      emit(AuthError(message: dioError.getDioErrorMessage()));
    } on Exception {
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
        return emit(AuthAuthenticated());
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

    final userInfoResponse = await _dio.get(
      '${Environment.apiUrl}/manage/info',
    );

    if (userInfoResponse.statusCode == 200) {
      return emit(AuthAuthenticated());
    }

    return emit(AuthUnauthenticated());
  }

  Future<void> _onLogoutEvent(
    LogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _cookieJar.deleteAll();
      emit(AuthUnauthenticated());
    } on Exception {
      emit(AuthError(message: 'Failed to log out. Please try again.'));
    }
  }
}
