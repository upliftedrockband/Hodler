import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/models/fiat_currency.dart';
import '../../auth/domain/user.dart';
import '../data/settings_service.dart';
import '../domain/change_display_currency_request.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsErrorKeys {
  static const String serviceNotAvailable = 'settingsServiceNotAvailable';
  static const String failedToChangeDisplayCurrency =
      'failedToChangeDisplayCurrency';
  static const String failedToBackupPortfolio = 'failedToBackupPortfolio';
  static const String failedToRestorePortfolio = 'failedToRestorePortfolio';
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
    on<BackupPortfolio>(_onBackupPortfolio);
    on<RestorePortfolio>(_onRestorePortfolio);
  }

  Future<void> _onLoadSettings(
      LoadSettings event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());
    try {
      if (_settingsService == null) {
        emit(SettingsLoaded(
          user: const UserModel(email: 'user@example.com', isAuthenticated: true),
        ));
        return;
      }
      final result = await _settingsService.getAccountSettings();
      await result.fold(
        (settings) async {
          final displayCurrency = FiatCurrency.values.firstWhere(
            (c) => c.code == settings.displayCurrencyTicker,
            orElse: () => FiatCurrency.usDollar,
          );
          emit(SettingsLoaded(
            user: const UserModel(email: 'user@example.com', isAuthenticated: true),
            displayCurrency: displayCurrency,
            taxExemptionHoldingPeriod: settings.taxExemptionHoldingPeriod,
          ));
        },
        (_) async {
          emit(SettingsLoaded(
            user: const UserModel(email: 'user@example.com', isAuthenticated: true),
          ));
        },
      );
    } catch (e) {
      emit(SettingsLoaded(
        user: const UserModel(email: 'user@example.com', isAuthenticated: true),
      ));
    }
  }

  Future<void> _onAddApiKey(
      AddApiKey event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());
    try {
      await Future.delayed(const Duration(seconds: 2));
      emit(ApiKeyAdded());
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onChangeThemeMode(
      ChangeThemeMode event, Emitter<SettingsState> emit) async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      emit(ThemeModeChanged(themeMode: event.themeMode));
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onChangeLanguage(
      ChangeLanguage event, Emitter<SettingsState> emit) async {
    try {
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
      final result = await _settingsService.changeDisplayCurrency(request);
      result.fold(
        (wasChanged) {
          emit(DisplayCurrencyChanged(
            currency: event.currency,
            wasChanged: wasChanged,
          ));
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
      await Future.delayed(const Duration(seconds: 1));
      emit(PasswordChanged());
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onBackupPortfolio(
      BackupPortfolio event, Emitter<SettingsState> emit) async {
    if (_settingsService == null) {
      emit(SettingsError(message: SettingsErrorKeys.serviceNotAvailable));
      return;
    }

    emit(SettingsLoading());

    try {
      final result = await _settingsService.exportPortfolio(
        encryptionKey: event.encryptionKey,
      );

      result.fold(
        (bytes) => emit(PortfolioBackupCompleted(bytes: bytes)),
        (errorMessage) => emit(SettingsError(message: errorMessage)),
      );
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }

  Future<void> _onRestorePortfolio(
      RestorePortfolio event, Emitter<SettingsState> emit) async {
    if (_settingsService == null) {
      emit(SettingsError(message: SettingsErrorKeys.serviceNotAvailable));
      return;
    }

    emit(SettingsLoading());

    try {
      final result = await _settingsService.importPortfolio(
        event.fileBytes,
        encryptionKey: event.encryptionKey,
      );

      result.fold(
        (_) => emit(const PortfolioRestoreCompleted()),
        (errorMessage) => emit(SettingsError(message: errorMessage)),
      );
    } catch (e) {
      emit(SettingsError(message: e.toString()));
    }
  }
}
