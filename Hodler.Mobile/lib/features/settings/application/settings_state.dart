import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../../core/models/fiat_currency.dart';
import '../../auth/domain/user.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {
  final ThemeMode themeMode = ThemeMode.system;
  final String languageCode = 'en';
  final FiatCurrency displayCurrency = FiatCurrency.usDollar;
  final int taxExemptionHoldingPeriod = 1;

  const SettingsInitial();
}

/// Locally cached preferences, emitted before authentication completes so the
/// app can apply the theme, language and currency the user last used.
class SettingsCached extends SettingsState {
  final ThemeMode themeMode;
  final String languageCode;
  final FiatCurrency displayCurrency;
  final int taxExemptionHoldingPeriod;

  const SettingsCached({
    required this.themeMode,
    required this.languageCode,
    required this.displayCurrency,
    required this.taxExemptionHoldingPeriod,
  });

  SettingsCached copyWith({
    ThemeMode? themeMode,
    String? languageCode,
    FiatCurrency? displayCurrency,
    int? taxExemptionHoldingPeriod,
  }) {
    return SettingsCached(
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
      displayCurrency: displayCurrency ?? this.displayCurrency,
      taxExemptionHoldingPeriod:
          taxExemptionHoldingPeriod ?? this.taxExemptionHoldingPeriod,
    );
  }

  @override
  List<Object?> get props => [
    themeMode,
    languageCode,
    displayCurrency,
    taxExemptionHoldingPeriod,
  ];
}

class SettingsLoading extends SettingsState {}

class SettingsLoaded extends SettingsState {
  final UserModel user;
  final ThemeMode themeMode;
  final String languageCode;
  final FiatCurrency displayCurrency;
  final int taxExemptionHoldingPeriod;

  const SettingsLoaded({
    required this.user,
    required this.themeMode,
    required this.languageCode,
    required this.displayCurrency,
    required this.taxExemptionHoldingPeriod,
  });

  SettingsLoaded copyWith({
    UserModel? user,
    ThemeMode? themeMode,
    String? languageCode,
    FiatCurrency? displayCurrency,
    int? taxExemptionHoldingPeriod,
  }) {
    return SettingsLoaded(
      user: user ?? this.user,
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
      displayCurrency: displayCurrency ?? this.displayCurrency,
      taxExemptionHoldingPeriod:
          taxExemptionHoldingPeriod ?? this.taxExemptionHoldingPeriod,
    );
  }

  @override
  List<Object?> get props => [
    user,
    themeMode,
    languageCode,
    displayCurrency,
    taxExemptionHoldingPeriod,
  ];
}

class ApiKeyAdded extends SettingsState {}

class ThemeModeChanged extends SettingsState {
  final ThemeMode themeMode;

  const ThemeModeChanged({required this.themeMode});

  @override
  List<Object?> get props => [themeMode];
}

class LanguageChanged extends SettingsState {
  final String languageCode;

  const LanguageChanged({required this.languageCode});

  @override
  List<Object?> get props => [languageCode];
}

class DisplayCurrencyChanged extends SettingsState {
  final FiatCurrency currency;
  final bool wasChanged;

  const DisplayCurrencyChanged({
    required this.currency,
    required this.wasChanged,
  });

  @override
  List<Object?> get props => [currency, wasChanged];
}

class TaxExemptionPeriodChanged extends SettingsState {
  final int holdingPeriodInYears;

  const TaxExemptionPeriodChanged({required this.holdingPeriodInYears});

  @override
  List<Object?> get props => [holdingPeriodInYears];
}

class ProfileUpdated extends SettingsState {}

class PasswordChanged extends SettingsState {}

class SettingsError extends SettingsState {
  final String message;

  const SettingsError({required this.message});

  @override
  List<Object?> get props => [message];
}

class PortfolioBackupCompleted extends SettingsState {
  final Uint8List bytes;

  const PortfolioBackupCompleted({required this.bytes});

  @override
  List<Object?> get props => [bytes];
}

class PortfolioRestoreCompleted extends SettingsState {
  const PortfolioRestoreCompleted();

  @override
  List<Object?> get props => [];
}
