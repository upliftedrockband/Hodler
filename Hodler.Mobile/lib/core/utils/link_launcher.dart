import 'package:flutter/material.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [url] in the platform browser and shows a localized error if the
/// link cannot be opened.
Future<void> openExternalLink(BuildContext context, String url) async {
  var launched = false;
  try {
    launched = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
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
