import 'package:flutter/material.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [url] in the platform browser and shows a localized error if the
/// link cannot be opened.
Future<void> openExternalLink(BuildContext context, String url) =>
    openExternalUri(context, Uri.parse(url));

/// Same contract as [openExternalLink] for an already built [uri]. Custom
/// schemes such as `bitcoin:` are handed to the platform the same way, so a
/// wallet request opens in the user's wallet instead of an in-app browser.
Future<void> openExternalUri(BuildContext context, Uri uri) async {
  var launched = false;
  try {
    launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    launched = false;
  }
  if (!launched && context.mounted) {
    NotificationService().error(
      context,
      AppLocalizations.of(context)!.externalLinkOpenFailed,
    );
  }
}
