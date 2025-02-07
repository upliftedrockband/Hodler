import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_events.dart';
import 'auth_service.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService;

  AuthBloc({required AuthService authService})
      : _authService = authService,
        super(AuthInitial()) {
    on<LoginEvent>(_onLoginEvent);
    on<RegisterEvent>(_onRegisterEvent);
    on<CheckAuthEvent>(_onCheckAuthEvent);
  }

  Future<void> _onLoginEvent(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final loggedIn = await _authService.login(event.email, event.password);
      if (loggedIn) {
        emit(AuthAuthenticated());
      } else {
        emit(AuthError(message: 'Login failed'));
      }
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onRegisterEvent(
      RegisterEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final registered =
          await _authService.register(event.email, event.password);
      if (registered) {
        emit(AuthAuthenticated());
      } else {
        emit(AuthError(message: 'Registration failed'));
      }
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onCheckAuthEvent(
      CheckAuthEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    // TODO: Implement logic to check if the user is already authenticated (e.g., using a token)
    // For now, assume the user is unauthenticated
    emit(AuthUnauthenticated());
  }
}
