import 'package:flutter/material.dart';
import 'package:hodler/core/desktop/desktop_update_service.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/hodler_buttons.dart';
import 'package:hodler/core/widgets/settings_section_header.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Hosts the global "update available" banner over the whole app.
class DesktopUpdateBannerHost extends StatelessWidget {
  const DesktopUpdateBannerHost({
    super.key,
    required this.service,
    required this.child,
  });

  final DesktopUpdateService service;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: service,
      child: child,
      builder: (context, page) {
        return Stack(
          children: [
            ?page,
            if (service.showBanner)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                        child: _DesktopUpdateBanner(service: service),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DesktopUpdateBanner extends StatelessWidget {
  const _DesktopUpdateBanner({required this.service});

  final DesktopUpdateService service;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final status = service.status;
    final version = service.release?.version ?? '';

    final title = switch (status) {
      DesktopUpdateStatus.available => l10n.desktopUpdateAvailable,
      DesktopUpdateStatus.downloading => l10n.desktopUpdateDownloading,
      DesktopUpdateStatus.installing => l10n.desktopUpdateInstalling,
      DesktopUpdateStatus.error => l10n.desktopUpdateFailed,
      _ => l10n.desktopUpdateAvailable,
    };
    final body = switch (status) {
      DesktopUpdateStatus.available => l10n.desktopUpdateAvailableWithVersion(
        version,
      ),
      DesktopUpdateStatus.downloading =>
        service.downloadProgress == null
            ? l10n.desktopUpdateDownloading
            : '${(service.downloadProgress! * 100).round()}%',
      DesktopUpdateStatus.installing => l10n.desktopUpdateRestarting,
      DesktopUpdateStatus.error => service.error ?? l10n.desktopUpdateFailed,
      _ => '',
    };

    return Material(
      color: cs.surface,
      elevation: 8,
      shadowColor: Colors.black54,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppThemes.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                status == DesktopUpdateStatus.error
                    ? Icons.error_outline
                    : Icons.system_update_alt,
                color: AppThemes.primary,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  if (status == DesktopUpdateStatus.downloading) ...[
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: service.downloadProgress),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (status == DesktopUpdateStatus.available ||
                status == DesktopUpdateStatus.error)
              FilledButton(
                onPressed:
                    status == DesktopUpdateStatus.downloading ||
                        status == DesktopUpdateStatus.installing
                    ? null
                    : service.installUpdate,
                style: FilledButton.styleFrom(
                  backgroundColor: AppThemes.primary,
                  foregroundColor: AppThemes.onAccent,
                ),
                child: Text(
                  status == DesktopUpdateStatus.error
                      ? l10n.desktopUpdateRetry
                      : l10n.desktopUpdateUpgrade,
                ),
              )
            else if (status == DesktopUpdateStatus.downloading ||
                status == DesktopUpdateStatus.installing)
              const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            Semantics(
              button: true,
              label: l10n.close,
              child: IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed:
                    status == DesktopUpdateStatus.downloading ||
                        status == DesktopUpdateStatus.installing
                    ? null
                    : service.dismissBanner,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Settings card with the current version, update status and manual check.
class DesktopUpdateSection extends StatelessWidget {
  const DesktopUpdateSection({super.key, required this.service});

  final DesktopUpdateService service;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: context.glassCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsSectionHeader(
            icon: Icons.system_update,
            title: l10n.updates,
          ),
          const Divider(indent: 16, endIndent: 16),
          AnimatedBuilder(
            animation: service,
            builder: (context, _) {
              final status = service.status;
              final release = service.release;
              final statusText = switch (status) {
                DesktopUpdateStatus.checking => l10n.desktopCheckingForUpdates,
                DesktopUpdateStatus.upToDate => l10n.desktopUpToDate,
                DesktopUpdateStatus.available => l10n
                    .desktopUpdateAvailableWithVersion(release?.version ?? ''),
                DesktopUpdateStatus.downloading => l10n.desktopUpdateDownloading,
                DesktopUpdateStatus.installing => l10n.desktopUpdateInstalling,
                DesktopUpdateStatus.error =>
                  service.error ?? l10n.desktopUpdateFailed,
                DesktopUpdateStatus.idle => l10n.desktopUpdatesDescription,
              };
              final busy =
                  status == DesktopUpdateStatus.checking ||
                  status == DesktopUpdateStatus.downloading ||
                  status == DesktopUpdateStatus.installing;
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${l10n.appVersion} ${service.currentVersion}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      statusText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: status == DesktopUpdateStatus.error
                            ? theme.colorScheme.error
                            : muted,
                        height: 1.45,
                      ),
                    ),
                    if (status == DesktopUpdateStatus.downloading) ...[
                      const SizedBox(height: 10),
                      LinearProgressIndicator(value: service.downloadProgress),
                    ],
                    const SizedBox(height: 12),
                    if (status == DesktopUpdateStatus.available ||
                        status == DesktopUpdateStatus.error)
                      PrimaryButton(
                        label: release == null
                            ? l10n.desktopCheckForUpdates
                            : (status == DesktopUpdateStatus.error
                                  ? l10n.desktopUpdateRetry
                                  : l10n.desktopUpdateUpgrade),
                        icon: release == null
                            ? Icons.refresh
                            : Icons.system_update_alt,
                        onPressed: release == null
                            ? () => service.checkForUpdates(manual: true)
                            : service.installUpdate,
                      )
                    else
                      SecondaryButton(
                        label: l10n.desktopCheckForUpdates,
                        icon: Icons.refresh,
                        onPressed: busy
                            ? null
                            : () => service.checkForUpdates(manual: true),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
