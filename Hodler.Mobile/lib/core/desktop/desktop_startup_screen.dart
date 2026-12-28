import 'package:flutter/material.dart';
import 'package:hodler/core/desktop/local_server_controller.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Startup / error surface shown while the All-in-One local stack boots.
class DesktopStartupScreen extends StatelessWidget {
  const DesktopStartupScreen({
    super.key,
    required this.stage,
    required this.error,
    required this.logsDir,
    required this.onRetry,
    required this.onQuit,
  });

  final LocalServerStage stage;
  final String? error;
  final String? logsDir;
  final VoidCallback onRetry;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hodler',
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context)!;
          final theme = Theme.of(context);
          final cs = theme.colorScheme;
          final failed = error != null;
          return Scaffold(
            body: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: context.glassCard,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(
                          failed
                              ? Icons.error_outline
                              : Icons.hourglass_top_rounded,
                          size: 36,
                          color: failed ? AppThemes.error : AppThemes.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          failed
                              ? l10n.desktopStartupFailedTitle
                              : l10n.desktopStartingTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          failed
                              ? (error ?? l10n.desktopStartupFailedBody)
                              : l10n.desktopStartingBody,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 22),
                        if (!failed) ...[
                          const Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _stageLabel(l10n, stage),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ] else ...[
                          if (logsDir != null && logsDir!.isNotEmpty) ...[
                            Text(
                              l10n.desktopLogsLabel,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            SelectableText(
                              logsDir!,
                              textAlign: TextAlign.center,
                              style: AppThemes.mono(11, cs.onSurfaceVariant),
                            ),
                            const SizedBox(height: 20),
                          ],
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: onQuit,
                                  child: Text(l10n.desktopQuit),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: FilledButton(
                                  onPressed: onRetry,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppThemes.primary,
                                    foregroundColor: AppThemes.onAccent,
                                  ),
                                  child: Text(l10n.desktopRetry),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _stageLabel(AppLocalizations l10n, LocalServerStage stage) {
    return switch (stage) {
      LocalServerStage.preparing => l10n.desktopStagePreparing,
      LocalServerStage.initializingDatabase =>
        l10n.desktopStageInitializingDatabase,
      LocalServerStage.startingDatabase => l10n.desktopStageStartingDatabase,
      LocalServerStage.startingApi => l10n.desktopStageStartingApi,
      LocalServerStage.waitingForServer =>
        l10n.desktopStageWaitingForServer,
      LocalServerStage.ready => l10n.desktopStageStartingApi,
      LocalServerStage.stopping => l10n.desktopStageStopping,
    };
  }
}
