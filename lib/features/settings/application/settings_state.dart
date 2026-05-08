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

class SettingsInitial extends SettingsState {}

class SettingsLoading extends SettingsState {}

class SettingsLoaded extends SettingsState {
  final UserModel user;
  final ThemeMode themeMode;
  final String languageCode;
  final FiatCurrency displayCurrency;

  const SettingsLoaded({
    required this.user,
    this.themeMode = ThemeMode.dark,
    this.languageCode = 'en',
    this.displayCurrency = FiatCurrency.usDollar,
  });

  SettingsLoaded copyWith({
    UserModel? user,
    ThemeMode? themeMode,
    String? languageCode,
    FiatCurrency? displayCurrency,
  }) {
    return SettingsLoaded(
      user: user ?? this.user,
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
      displayCurrency: displayCurrency ?? this.displayCurrency,
    );
  }

  @override
  List<Object?> get props => [user, themeMode, languageCode, displayCurrency];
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
