import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/models/fiat_currency.dart';
import '../../auth/domain/user.dart';
import '../data/settings_service.dart';
import '../data/settings_storage_service.dart';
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
  final SettingsStorageService _settingsStorage;
  SettingsLoaded? _lastLoadedState;
  SettingsCached? _cachedState;

  static ThemeMode? _parseTheme(String theme) => switch (theme) {
    'Light' => ThemeMode.light,
    'Dark' => ThemeMode.dark,
    'System' => ThemeMode.system,
    _ => null,
  };

  static FiatCurrency _parseCurrency(String? code) {
    return FiatCurrency.values.firstWhere(
      (c) => c.code == code,
      orElse: () => FiatCurrency.usDollar,
    );
  }

  SettingsBloc({
    required SettingsService settingsService,
    required SettingsStorageService settingsStorage,
  }) : _settingsService = settingsService,
       _settingsStorage = settingsStorage,
       super(SettingsInitial()) {
    on<LoadSettings>(_onLoadSettings);
    on<LoadCachedSettings>(_onLoadCachedSettings);
    on<ResetSettings>(_onResetSettings);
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

  SettingsCached _toCachedState(SettingsLoaded state) {
    return SettingsCached(
      themeMode: state.themeMode,
      languageCode: state.languageCode,
      displayCurrency: state.displayCurrency,
      taxExemptionHoldingPeriod: state.taxExemptionHoldingPeriod,
    );
  }

  void _rememberSettings(SettingsCached state) {
    _cachedState = state;
    unawaited(
      _settingsStorage.saveSettings(
        CachedSettings(
          themeMode: state.themeMode,
          languageCode: state.languageCode,
          displayCurrencyCode: state.displayCurrency.code,
          taxExemptionHoldingPeriod: state.taxExemptionHoldingPeriod,
        ),
      ),
    );
  }

  Future<void> _onLoadCachedSettings(
    LoadCachedSettings event,
    Emitter<SettingsState> emit,
  ) async {
    final cached = await _settingsStorage.getSettings();
    if (cached == null) {
      return;
    }
    // Don't overwrite settings that were fetched from the API in the meantime.
    if (state is SettingsLoaded) {
      return;
    }
    final cachedState = SettingsCached(
      themeMode: cached.themeMode,
      languageCode: cached.languageCode,
      displayCurrency: _parseCurrency(cached.displayCurrencyCode),
      taxExemptionHoldingPeriod: cached.taxExemptionHoldingPeriod,
    );
    _cachedState = cachedState;
    emit(cachedState);
  }

  Future<void> _onResetSettings(
    ResetSettings event,
    Emitter<SettingsState> emit,
  ) async {
    _lastLoadedState = null;
    if (_cachedState != null) {
      emit(_cachedState!);
    } else {
      emit(SettingsInitial());
    }
  }

  Future<void> _onLoadSettings(
    LoadSettings event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final result = await _settingsService.getAccountSettings();
      result.fold(
        (settings) {
          final loaded = SettingsLoaded(
            user: UserModel(
              email: settings.email,
              isAuthenticated: true,
              displayName: settings.displayName.isNotEmpty
                  ? settings.displayName
                  : null,
              avatarBase64: settings.avatarBase64,
              avatarContentType: settings.avatarContentType,
            ),
            themeMode: _parseTheme(settings.theme) ?? ThemeMode.dark,
            languageCode: settings.language,
            displayCurrency: _parseCurrency(settings.displayCurrencyTicker),
            taxExemptionHoldingPeriod: settings.taxExemptionHoldingPeriod,
          );
          _lastLoadedState = loaded;
          _rememberSettings(_toCachedState(loaded));
          emit(loaded);
        },
        (error) {
          emit(_fallbackState(error));
        },
      );
    } catch (e) {
      emit(_fallbackState(e.toString()));
    }
  }

  /// Keeps the last known preferences visible when a refresh fails instead of
  /// dropping the app back to defaults.
  SettingsState _fallbackState(String error) {
    if (_lastLoadedState != null) {
      return _lastLoadedState!;
    }
    if (_cachedState != null) {
      return _cachedState!;
    }
    return SettingsError(message: error);
  }

  Future<void> _onAddApiKey(
    AddApiKey event,
    Emitter<SettingsState> emit,
  ) async {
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
    ChangeThemeMode event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      await _settingsService.changeTheme(event.themeMode);
      _applyThemeMode(event.themeMode);
      emit(ThemeModeChanged(themeMode: event.themeMode));
      _emitCurrentPreferences(emit);
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onChangeLanguage(
    ChangeLanguage event,
    Emitter<SettingsState> emit,
  ) async {
    // Language changes are applied locally even if the API call fails, so the
    // cached value is updated in both branches.
    try {
      await _settingsService.changeLanguage(event.languageCode);
    } catch (_) {
      // Ignore API failures; keep the locally selected language.
    }
    _applyLanguageCode(event.languageCode);
    emit(LanguageChanged(languageCode: event.languageCode));
    _emitCurrentPreferences(emit);
  }

  /// The freshest preferences available: the cached snapshot, falling back to
  /// the last authenticated state.
  SettingsCached? get _preferences {
    if (_cachedState != null) {
      return _cachedState;
    }
    if (_lastLoadedState != null) {
      return _toCachedState(_lastLoadedState!);
    }
    return null;
  }

  void _applyThemeMode(ThemeMode themeMode) {
    if (_lastLoadedState != null) {
      _lastLoadedState = _lastLoadedState!.copyWith(themeMode: themeMode);
    }
    final prefs = _preferences;
    if (prefs != null) {
      _rememberSettings(prefs.copyWith(themeMode: themeMode));
    }
  }

  void _applyLanguageCode(String languageCode) {
    if (_lastLoadedState != null) {
      _lastLoadedState = _lastLoadedState!.copyWith(languageCode: languageCode);
    }
    final prefs = _preferences;
    if (prefs != null) {
      _rememberSettings(prefs.copyWith(languageCode: languageCode));
    }
  }

  /// Emits the freshest preferences available so the theme/locale listeners in
  /// the app react to the change.
  void _emitCurrentPreferences(Emitter<SettingsState> emit) {
    if (_lastLoadedState != null) {
      emit(_lastLoadedState!);
    } else if (_cachedState != null) {
      emit(_cachedState!);
    }
  }

  Future<void> _onChangeDisplayCurrency(
    ChangeDisplayCurrency event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final request = ChangeDisplayCurrencyRequestContract(
        newDisplayCurrency: event.currency,
      );
      final result = await _settingsService.changeDisplayCurrency(request);
      result.fold(
        (wasChanged) {
          emit(
            DisplayCurrencyChanged(
              currency: event.currency,
              wasChanged: wasChanged,
            ),
          );
          if (_lastLoadedState != null) {
            _lastLoadedState = _lastLoadedState!.copyWith(
              displayCurrency: event.currency,
            );
          }
          final prefs = _preferences;
          if (prefs != null) {
            _rememberSettings(prefs.copyWith(displayCurrency: event.currency));
          }
          _emitCurrentPreferences(emit);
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
    ChangeTaxExemptionPeriod event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final result = await _settingsService.changeTaxExemptionPeriod(
        event.holdingPeriodInYears,
      );
      result.fold(
        (_) {
          emit(
            TaxExemptionPeriodChanged(
              holdingPeriodInYears: event.holdingPeriodInYears,
            ),
          );
          if (_lastLoadedState != null) {
            _lastLoadedState = _lastLoadedState!.copyWith(
              taxExemptionHoldingPeriod: event.holdingPeriodInYears,
            );
          }
          final prefs = _preferences;
          if (prefs != null) {
            _rememberSettings(
              prefs.copyWith(
                taxExemptionHoldingPeriod: event.holdingPeriodInYears,
              ),
            );
          }
          _emitCurrentPreferences(emit);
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
    UpdateProfile event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsLoading());
    try {
      final request = UpdateProfileRequestContract(
        displayName: event.displayName,
      );
      final result = await _settingsService.updateProfile(request);
      result.fold((_) {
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
      }, (errorMessage) => emit(SettingsError(message: errorMessage)));
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onChangePassword(
    ChangePassword event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsLoading());
    try {
      final request = ChangePasswordRequestContract(
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
      );
      final result = await _settingsService.changePassword(request);
      result.fold((_) {
        emit(PasswordChanged());
        add(const LoadSettings());
      }, (errorMessage) => emit(SettingsError(message: errorMessage)));
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onBackupPortfolio(
    BackupPortfolio event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final result = await _settingsService.exportPortfolio(
        encryptionKey: event.encryptionKey,
        format: event.format,
      );

      result.fold((bytes) {
        emit(PortfolioBackupCompleted(bytes: bytes));
        emit(_lastLoadedState!);
      }, (errorMessage) => emit(SettingsError(message: errorMessage)));
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onRestorePortfolio(
    RestorePortfolio event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsLoading());

    try {
      final result = await _settingsService.importPortfolio(
        event.fileBytes,
        encryptionKey: event.encryptionKey,
      );

      result.fold((_) {
        emit(const PortfolioRestoreCompleted());
        add(const LoadSettings());
      }, (errorMessage) => emit(SettingsError(message: errorMessage)));
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onUploadAvatar(
    UploadAvatar event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsLoading());
    try {
      final result = await _settingsService.uploadAvatar(
        event.imageBytes,
        event.fileName,
      );
      result.fold((profile) {
        if (_lastLoadedState != null) {
          _lastLoadedState = _lastLoadedState!.copyWith(
            user: profile.toUserModel(),
          );
        }
        emit(ProfileUpdated());
        add(const LoadSettings());
      }, (errorMessage) => emit(SettingsError(message: errorMessage)));
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }
}
