import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:identity_demo/core/services/formatting_service.dart';

class DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool copyPostfix;
  final Color? valueColor;

  const DetailRow({
    super.key,
    required this.label,
    required this.value,
    this.copyPostfix = false,
    this.valueColor,
  });

  bool get _shouldShorten {
    final l = label.toLowerCase();
    return l.contains('address') || l.contains('hash') || l.contains('id');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shortened = _shouldShorten ? FormattingService.shorten(value) : value;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    shortened,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: valueColor,
                    ),
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (copyPostfix)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.only(left: 8),
                    icon: Icon(
                      Icons.copy,
                      size: 16,
                      color:
                          theme.colorScheme.onSurface.withValues(alpha: 0.38),
                    ),
                    onPressed: () {
                      final l10n = AppLocalizations.of(context)!;
                      FormattingService.copyToClipboard(value);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.labelCopied(label))),
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
