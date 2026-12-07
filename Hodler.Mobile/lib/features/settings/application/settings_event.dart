import 'dart:typed_data';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../../core/models/fiat_currency.dart';
import '../domain/add_api_key_request.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadSettings extends SettingsEvent {
  const LoadSettings();
}

/// Applies the settings cached in local storage. Used on startup and after
/// logout, when there is no authenticated session to fetch them from the API.
class LoadCachedSettings extends SettingsEvent {
  const LoadCachedSettings();
}

/// Drops the authenticated settings snapshot (e.g. on logout) while keeping the
/// locally cached preferences active.
class ResetSettings extends SettingsEvent {
  const ResetSettings();
}

class AddApiKey extends SettingsEvent {
  final AddApiKeyRequestContract request;

  const AddApiKey({required this.request});

  @override
  List<Object?> get props => [request];
}

class ChangeThemeMode extends SettingsEvent {
  final ThemeMode themeMode;

  const ChangeThemeMode({required this.themeMode});

  @override
  List<Object?> get props => [themeMode];
}

class ChangeLanguage extends SettingsEvent {
  final String languageCode;

  const ChangeLanguage({required this.languageCode});

  @override
  List<Object?> get props => [languageCode];
}

class ChangeDisplayCurrency extends SettingsEvent {
  final FiatCurrency currency;

  const ChangeDisplayCurrency({required this.currency});

  @override
  List<Object?> get props => [currency];
}

class ChangeTaxExemptionPeriod extends SettingsEvent {
  final int holdingPeriodInYears;

  const ChangeTaxExemptionPeriod({required this.holdingPeriodInYears});

  @override
  List<Object?> get props => [holdingPeriodInYears];
}

class UpdateProfile extends SettingsEvent {
  final String displayName;
  final String email;

  const UpdateProfile({required this.displayName, required this.email});

  @override
  List<Object?> get props => [displayName, email];
}

class ChangePassword extends SettingsEvent {
  final String currentPassword;
  final String newPassword;

  const ChangePassword({
    required this.currentPassword,
    required this.newPassword,
  });

  @override
  List<Object?> get props => [currentPassword, newPassword];
}

class BackupPortfolio extends SettingsEvent {
  final String? encryptionKey;
  final String format;
  final bool acknowledgePlaintext;

  const BackupPortfolio({
    this.encryptionKey,
    this.format = 'json',
    this.acknowledgePlaintext = false,
  });

  @override
  List<Object?> get props => [encryptionKey, format, acknowledgePlaintext];
}

class RestorePortfolio extends SettingsEvent {
  final Uint8List fileBytes;
  final String? encryptionKey;

  const RestorePortfolio({required this.fileBytes, this.encryptionKey});

  @override
  List<Object?> get props => [fileBytes, encryptionKey];
}

class UploadAvatar extends SettingsEvent {
  final Uint8List imageBytes;
  final String fileName;

  const UploadAvatar({required this.imageBytes, required this.fileName});

  @override
  List<Object?> get props => [imageBytes, fileName];
}
