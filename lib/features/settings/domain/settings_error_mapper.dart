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
  return l10n.error(errorKey);
}
