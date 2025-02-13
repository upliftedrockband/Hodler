import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../data/auth_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService;

  AuthBloc({required AuthService authService})
      : _authService = authService,
        super(AuthInitial()) {
    on<LoginEvent>(_onLoginEvent);
    on<RegisterEvent>(_onRegisterEvent);
    on<CheckAuthEvent>(_onCheckAuthEvent);
    on<LogoutEvent>(_onLogoutEvent);
  }

  Future<void> _onLoginEvent(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final result = await _authService.login(event.email, event.password);
    result.fold(
      (error) => emit(AuthError(message: error)),
      (decodedToken) => emit(AuthAuthenticated(
          userId: decodedToken['sub'], email: decodedToken['email'])),
    );
  }

  Future<void> _onRegisterEvent(
      RegisterEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final result = await _authService.register(event.email, event.password);
      result.fold(
        (error) => emit(AuthError(message: error)),
        (decodedToken) => emit(AuthAuthenticated(
            userId: decodedToken['sub'], email: decodedToken['email'])),
      );
    } on Exception catch (exception) {
      emit(AuthError(message: exception.toString()));
    }
  }

  Future<void> _onCheckAuthEvent(
      CheckAuthEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    final accessToken = await _authService.getAccessToken();
    if (accessToken != null) {
      final decodedToken = JwtDecoder.decode(accessToken);
      emit(AuthAuthenticated(
          userId: decodedToken['sub'], email: decodedToken['email']));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onLogoutEvent(
      LogoutEvent event, Emitter<AuthState> emit) async {
    await _authService.logout();
    emit(AuthUnauthenticated());
  }
}
