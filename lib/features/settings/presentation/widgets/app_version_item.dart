import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/app_version.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Read-only caption that reports the running build's version.
///
/// It sits in the settings footer beside the account action rather than in a
/// section card: a version is metadata about the page, not a support topic.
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
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return MergeSemantics(
      child: FutureBuilder<String?>(
        future: _version,
        builder: (context, snapshot) {
          final version = snapshot.connectionState == ConnectionState.done
              ? snapshot.data ?? '—'
              : null;
          return Wrap(
            spacing: context.spacing.sm,
            runSpacing: context.spacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l10n.appVersion,
                style: context.theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              if (version != null)
                Text(
                  version,
                  // A build number is measured data: keep it tabular so the
                  // footer does not shift when the digits change.
                  style: AppThemes.mono(12, muted),
                ),
            ],
          );
        },
      ),
    );
  }
}
