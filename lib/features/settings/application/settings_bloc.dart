import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/domain/user.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc() : super(SettingsInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<AddApiKey>(_onAddApiKey);
  }

  Future<void> _onLoadSettings(
      LoadSettings event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());

    try {
      // Simulate network call or data fetching
      await Future.delayed(const Duration(seconds: 2));

      final user = UserModel(
        email: 'user@example.com',
        isAuthenticated: true,
      );

      emit(SettingsLoaded(user: user));
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onAddApiKey(
      AddApiKey event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());

    try {
      // Simulate network call or data fetching
      await Future.delayed(const Duration(seconds: 2));

      // Here you would typically send the request to your backend
      // For now, we just emit a success state
      emit(ApiKeyAdded());
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }
}
