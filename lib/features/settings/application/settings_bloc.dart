import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/models/fiat_currency.dart';
import '../../auth/domain/user.dart';
import '../data/settings_service.dart';
import '../domain/change_display_currency_request.dart';
import '../domain/change_password_request.dart';
import '../domain/update_profile_request.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsErrorKeys {
  static const String serviceNotAvailable = 'settingsServiceNotAvailable';
  static const String failedToChangeDisplayCurrency =
      'failedToChangeDisplayCurrency';
  static const String failedToChangeTaxExemptionPeriod =
      'failedToChangeTaxExemptionPeriod';
  static const String failedToBackupPortfolio = 'portfolioBackupError';
  static const String failedToRestorePortfolio = 'portfolioRestoreError';
  static const String failedToLoadProfile = 'failedToLoadProfile';
  static const String failedToUpdateProfile = 'failedToUpdateProfile';
  static const String failedToChangePassword = 'failedToChangePassword';
  static const String failedToUploadAvatar = 'failedToUploadAvatar';
}

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsService _settingsService;
  SettingsLoaded? _lastLoadedState;

  static ThemeMode? _parseTheme(String theme) => switch (theme) {
        'Light' => ThemeMode.light,
        'Dark' => ThemeMode.dark,
        'System' => ThemeMode.system,
        _ => null,
      };

  SettingsBloc({required SettingsService settingsService})
      : _settingsService = settingsService,
        super(SettingsInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<AddApiKey>(_onAddApiKey);
    on<ChangeThemeMode>(_onChangeThemeMode);
    on<ChangeLanguage>(_onChangeLanguage);
    on<ChangeDisplayCurrency>(_onChangeDisplayCurrency);
    on<ChangeTaxExemptionPeriod>(_onChangeTaxExemptionPeriod);
    on<UpdateProfile>(_onUpdateProfile);
    on<ChangePassword>(_onChangePassword);
    on<BackupPortfolio>(_onBackupPortfolio);
    on<RestorePortfolio>(_onRestorePortfolio);
    on<UploadAvatar>(_onUploadAvatar);
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final result = await _settingsService.getAccountSettings();
      result.fold(
        (settings) {
          _lastLoadedState = SettingsLoaded(
            user: UserModel(
              email: settings.email,
              isAuthenticated: true,
              displayName:
                  settings.displayName.isNotEmpty ? settings.displayName : null,
              avatarBase64: settings.avatarBase64,
              avatarContentType: settings.avatarContentType,
            ),
            themeMode: _parseTheme(settings.theme) ?? ThemeMode.dark,
            languageCode: settings.language,
            displayCurrency: FiatCurrency.values.firstWhere(
              (c) => c.code == settings.displayCurrencyTicker,
              orElse: () => FiatCurrency.usDollar,
            ),
            taxExemptionHoldingPeriod: settings.taxExemptionHoldingPeriod,
          );
          emit(_lastLoadedState!);
        },
        (error) {
          if (_lastLoadedState != null) {
            emit(_lastLoadedState!);
          } else {
            emit(SettingsError(message: error));
          }
        },
      );
    } catch (e) {
      if (_lastLoadedState != null) {
        emit(_lastLoadedState!);
      } else {
        emit(SettingsError(message: e.toString()));
      }
    }
  }

  Future<void> _onAddApiKey(
      AddApiKey event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());
    try {
      await Future.delayed(const Duration(seconds: 2));
      emit(ApiKeyAdded());
      add(const LoadSettings());
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onChangeThemeMode(
      ChangeThemeMode event, Emitter<SettingsState> emit) async {
    try {
      await _settingsService.changeTheme(event.themeMode);
      emit(ThemeModeChanged(themeMode: event.themeMode));
      if (_lastLoadedState != null) {
        _lastLoadedState =
            _lastLoadedState!.copyWith(themeMode: event.themeMode);
        emit(_lastLoadedState!);
      }
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onChangeLanguage(
      ChangeLanguage event, Emitter<SettingsState> emit) async {
    try {
      await _settingsService.changeLanguage(event.languageCode);
      emit(LanguageChanged(languageCode: event.languageCode));
      if (_lastLoadedState != null) {
        _lastLoadedState = _lastLoadedState!.copyWith(
          languageCode: event.languageCode,
        );
        emit(_lastLoadedState!);
      }
    } catch (e) {
      emit(LanguageChanged(languageCode: event.languageCode));
    }
  }

  Future<void> _onChangeDisplayCurrency(
      ChangeDisplayCurrency event, Emitter<SettingsState> emit) async {
    try {
      final request = ChangeDisplayCurrencyRequestContract(
        newDisplayCurrency: event.currency,
      );
      final result = await _settingsService.changeDisplayCurrency(request);
      result.fold(
        (wasChanged) {
          emit(DisplayCurrencyChanged(
              currency: event.currency, wasChanged: wasChanged));
          if (_lastLoadedState != null) {
            _lastLoadedState =
                _lastLoadedState!.copyWith(displayCurrency: event.currency);
            emit(_lastLoadedState!);
          }
        },
        (errorMessage) {
          emit(SettingsError(message: errorMessage));
        },
      );
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onChangeTaxExemptionPeriod(
      ChangeTaxExemptionPeriod event, Emitter<SettingsState> emit) async {
    try {
      final result = await _settingsService
          .changeTaxExemptionPeriod(event.holdingPeriodInYears);
      result.fold(
        (_) {
          emit(TaxExemptionPeriodChanged(
              holdingPeriodInYears: event.holdingPeriodInYears));
          if (_lastLoadedState != null) {
            _lastLoadedState = _lastLoadedState!.copyWith(
                taxExemptionHoldingPeriod: event.holdingPeriodInYears);
            emit(_lastLoadedState!);
          }
        },
        (errorMessage) {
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
      final request = UpdateProfileRequestContract(
        displayName: event.displayName,
      );
      final result = await _settingsService.updateProfile(request);
      result.fold(
        (_) {
          // Update the cached state with the new display name
          if (_lastLoadedState != null) {
            final updatedUser = UserModel(
              email: _lastLoadedState!.user.email,
              isAuthenticated: true,
              displayName: event.displayName,
              avatarBase64: _lastLoadedState!.user.avatarBase64,
              avatarContentType: _lastLoadedState!.user.avatarContentType,
            );
            _lastLoadedState = _lastLoadedState!.copyWith(user: updatedUser);
          }
          emit(ProfileUpdated());
          add(const LoadSettings());
        },
        (errorMessage) => emit(SettingsError(message: errorMessage)),
      );
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onChangePassword(
      ChangePassword event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());
    try {
      final request = ChangePasswordRequestContract(
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
      );
      final result = await _settingsService.changePassword(request);
      result.fold(
        (_) {
          emit(PasswordChanged());
          add(const LoadSettings());
        },
        (errorMessage) => emit(SettingsError(message: errorMessage)),
      );
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onBackupPortfolio(
      BackupPortfolio event, Emitter<SettingsState> emit) async {
    try {
      final result = await _settingsService.exportPortfolio(
        encryptionKey: event.encryptionKey,
        format: event.format,
      );

      result.fold(
        (bytes) {
          emit(PortfolioBackupCompleted(bytes: bytes));
          emit(_lastLoadedState!);
        },
        (errorMessage) => emit(SettingsError(message: errorMessage)),
      );
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onRestorePortfolio(
      RestorePortfolio event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());

    try {
      final result = await _settingsService.importPortfolio(
        event.fileBytes,
        encryptionKey: event.encryptionKey,
      );

      result.fold(
        (_) {
          emit(const PortfolioRestoreCompleted());
          add(const LoadSettings());
        },
        (errorMessage) => emit(SettingsError(message: errorMessage)),
      );
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onUploadAvatar(
      UploadAvatar event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());
    try {
      final result =
          await _settingsService.uploadAvatar(event.imageBytes, event.fileName);
      result.fold(
        (profile) {
          if (_lastLoadedState != null) {
            _lastLoadedState =
                _lastLoadedState!.copyWith(user: profile.toUserModel());
          }
          emit(ProfileUpdated());
          add(const LoadSettings());
        },
        (errorMessage) => emit(SettingsError(message: errorMessage)),
      );
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }
}
