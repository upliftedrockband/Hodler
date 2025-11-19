import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/domain/user.dart';
import '../data/settings_service.dart';
import '../domain/change_display_currency_request.dart';
import 'settings_event.dart';
import 'settings_state.dart';

// Error message keys for localization
class SettingsErrorKeys {
  static const String serviceNotAvailable = 'settingsServiceNotAvailable';
}

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsService? _settingsService;

  SettingsBloc({SettingsService? settingsService})
      : _settingsService = settingsService,
        super(SettingsInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<AddApiKey>(_onAddApiKey);
    on<ChangeThemeMode>(_onChangeThemeMode);
    on<ChangeLanguage>(_onChangeLanguage);
    on<ChangeDisplayCurrency>(_onChangeDisplayCurrency);
    on<UpdateProfile>(_onUpdateProfile);
    on<ChangePassword>(_onChangePassword);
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

  Future<void> _onChangeThemeMode(
      ChangeThemeMode event, Emitter<SettingsState> emit) async {
    try {
      // In a real app, you would save this to local storage or backend
      await Future.delayed(const Duration(milliseconds: 300));

      emit(ThemeModeChanged(themeMode: event.themeMode));
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onChangeLanguage(
      ChangeLanguage event, Emitter<SettingsState> emit) async {
    try {
      // In a real app, you would save this to local storage or backend
      await Future.delayed(const Duration(milliseconds: 300));

      emit(LanguageChanged(languageCode: event.languageCode));
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onChangeDisplayCurrency(
      ChangeDisplayCurrency event, Emitter<SettingsState> emit) async {
    if (_settingsService == null) {
      emit(SettingsError(message: SettingsErrorKeys.serviceNotAvailable));
      return;
    }

    emit(SettingsLoading());

    try {
      final request = ChangeDisplayCurrencyRequestContract(
        newDisplayCurrency: event.currency,
      );

      final result = await _settingsService!.changeDisplayCurrency(request);

      result.fold(
        (wasChanged) {
          // Success - emit state with currency and whether it was actually changed
          emit(DisplayCurrencyChanged(
            currency: event.currency,
            wasChanged: wasChanged,
          ));
        },
        (errorMessage) {
          // Error
          emit(SettingsError(message: errorMessage));
        },
      );
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onUpdateProfile(
      UpdateProfile event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());

    try {
      // Simulate API call to update profile
      await Future.delayed(const Duration(seconds: 1));

      emit(ProfileUpdated());
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onChangePassword(
      ChangePassword event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());

    try {
      // Simulate API call to change password
      await Future.delayed(const Duration(seconds: 1));

      emit(PasswordChanged());
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }
}
