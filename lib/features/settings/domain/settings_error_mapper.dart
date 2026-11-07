import 'package:flutter/widgets.dart';
import 'package:hodler/features/settings/application/settings_bloc.dart';
import 'package:hodler/l10n/app_localizations.dart';

String localizedSettingsError(BuildContext context, String errorKey) {
  final l10n = AppLocalizations.of(context)!;
  if (errorKey == SettingsErrorKeys.serviceNotAvailable) {
    return l10n.settingsServiceNotAvailable;
  }
  if (errorKey == SettingsErrorKeys.failedToChangeDisplayCurrency) {
    return l10n.failedToChangeDisplayCurrency;
  }

  if (errorKey == SettingsErrorKeys.failedToChangeTaxExemptionPeriod) {
    return l10n.failedToChangeTaxExemptionPeriod;
  }

  if (errorKey == SettingsErrorKeys.failedToBackupPortfolio) {
    return l10n.portfolioBackupError;
  }

  if (errorKey == SettingsErrorKeys.failedToRestorePortfolio) {
    return l10n.portfolioRestoreError;
  }

  if (errorKey == SettingsErrorKeys.failedToLoadProfile) {
    return l10n.failedToLoadProfile;
  }

  if (errorKey == SettingsErrorKeys.failedToUpdateProfile) {
    return l10n.failedToUpdateProfile;
  }

  if (errorKey == SettingsErrorKeys.failedToChangePassword) {
    return l10n.failedToChangePassword;
  }

  if (errorKey == SettingsErrorKeys.failedToUploadAvatar) {
    return l10n.failedToUploadAvatar;
  }

  return l10n.error(errorKey);
}
