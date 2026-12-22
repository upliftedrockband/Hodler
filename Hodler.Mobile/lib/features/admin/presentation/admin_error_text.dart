import 'package:flutter/widgets.dart';
import 'package:hodler/features/admin/data/admin_service.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Localized text for an [AdminErrorKeys] value. Anything else is the
/// server's own plain-text explanation and is shown as-is.
String localizedAdminError(BuildContext context, String error) {
  final l10n = AppLocalizations.of(context)!;
  switch (error) {
    case AdminErrorKeys.forbidden:
      return l10n.adminForbidden;
    case AdminErrorKeys.loadUsersFailed:
      return l10n.adminLoadUsersFailed;
    case AdminErrorKeys.actionFailed:
      return l10n.adminActionFailed;
    case AdminErrorKeys.loadSettingsFailed:
      return l10n.adminLoadSettingsFailed;
    case AdminErrorKeys.saveSettingsFailed:
      return l10n.adminSaveSettingsFailed;
    default:
      return error;
  }
}
