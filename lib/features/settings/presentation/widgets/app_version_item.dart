import 'package:flutter/material.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/app_version.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Read-only settings row that reports the running build's version.
///
/// It is not tappable, so it carries no chevron; the geometry matches
/// [SettingsListItem] so its label lines up with the rows above it.
class AppVersionItem extends StatefulWidget {
  const AppVersionItem({super.key});

  @override
  State<AppVersionItem> createState() => _AppVersionItemState();
}

class _AppVersionItemState extends State<AppVersionItem> {
  late final Future<String?> _version = AppVersion.load();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MergeSemantics(
      child: Padding(
        padding: context.insets.md,
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withAlpha(20),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.info_outline,
                color: Theme.of(context).colorScheme.primary,
                size: UiConstants.iconSizeMd,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                l10n.appVersion,
                style: context.theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            FutureBuilder<String?>(
              future: _version,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const SizedBox.shrink();
                }
                return Text(
                  snapshot.data ?? '—',
                  style: context.theme.textTheme.bodySmall,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
