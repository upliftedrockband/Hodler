import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Shows a temporary password exactly once, with a copy button.
///
/// The server never returns it again, so the dialog cannot be dismissed by
/// tapping outside it; the administrator closes it deliberately.
Future<void> showTemporaryPasswordDialog(
  BuildContext context, {
  required String email,
  required String temporaryPassword,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => TemporaryPasswordDialog(
      email: email,
      temporaryPassword: temporaryPassword,
    ),
  );
}

class TemporaryPasswordDialog extends StatefulWidget {
  const TemporaryPasswordDialog({
    super.key,
    required this.email,
    required this.temporaryPassword,
  });

  final String email;
  final String temporaryPassword;

  @override
  State<TemporaryPasswordDialog> createState() =>
      _TemporaryPasswordDialogState();
}

class _TemporaryPasswordDialogState extends State<TemporaryPasswordDialog> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.temporaryPassword));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(l10n.adminTemporaryPasswordTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.email, style: theme.textTheme.titleSmall),
            SizedBox(height: context.spacing.md),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.spacing.md,
                vertical: context.spacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppThemes.raised(context, 0.06),
                borderRadius: BorderRadius.circular(context.radii.sm),
                border: Border.all(color: AppThemes.hairline(context)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      widget.temporaryPassword,
                      key: const Key('temporaryPasswordText'),
                      style: AppThemes.mono(16, theme.colorScheme.onSurface),
                    ),
                  ),
                  IconButton(
                    tooltip: _copied
                        ? l10n.copiedToClipboard
                        : l10n.adminCopyPassword,
                    icon: Icon(_copied ? Icons.check : Icons.copy, size: 18),
                    onPressed: _copy,
                  ),
                ],
              ),
            ),
            SizedBox(height: context.spacing.md),
            Text(
              l10n.adminTemporaryPasswordNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.twoFactorDone),
        ),
      ],
    );
  }
}
