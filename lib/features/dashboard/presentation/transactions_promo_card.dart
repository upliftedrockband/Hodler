import 'package:flutter/material.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/l10n/app_localizations.dart';

class TransactionsPromoCard extends StatelessWidget {
  final VoidCallback onTap;

  const TransactionsPromoCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        hoverColor: AppThemes.primary.withValues(alpha: 0.08),
        splashColor: AppThemes.primary.withValues(alpha: 0.15),
        highlightColor: AppThemes.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppThemes.primary.withValues(alpha: 0.15),
                AppThemes.primary.withValues(alpha: 0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppThemes.primary.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.receipt_long, size: 20, color: AppThemes.primary),
              const SizedBox(height: 16),
              Text(
                l10n.transactions,
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.browseLedgerDescription,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.viewLedger,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                      color: AppThemes.primary,
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 16, color: AppThemes.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
