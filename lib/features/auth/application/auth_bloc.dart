import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
    _cookieJar =
        PersistCookieJar(storage: FileStorage('${directory.path}/cookies'));
    _dio.interceptors.add(CookieManager(_cookieJar));
  }

  Future<void> _onLoginEvent(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await _dio.post(
        '${Environment.apiUrl}/login',
        data: {
          "email": event.email,
          "password": event.password,
        },
      );

      if (response.statusCode == 200) {
        // todo: this dilevers 404!!
        // final userInfoResponse = await _dio.get(
        //   '${Environment.apiUrl}/manage/info',
        // );
        return emit(AuthAuthenticated(email: 'email'));
      }
    } on Exception catch (exception) {
      emit(AuthError(message: exception.toString()));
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
        return emit(AuthAuthenticated(email: response.data['email']));
      }
    } on Exception catch (exception) {
      emit(AuthError(message: exception.toString()));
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
        return emit(AuthAuthenticated(email: userInfoResponse.data['email']));
      }

      return emit(AuthUnauthenticated());
    } on Exception catch (e) {
      emit(
          AuthError(message: 'Something went wrong when checking auth status'));
    }
  }

  Future<void> _onLogoutEvent(
    LogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    await _cookieJar.deleteAll();
    emit(AuthUnauthenticated());
  }
}
