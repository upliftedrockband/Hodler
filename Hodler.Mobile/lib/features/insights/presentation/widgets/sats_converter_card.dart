import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_card.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_format.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Converts an amount of bitcoin into satoshis and into fiat at the live price.
///
/// The converter is always readable: the price is public market data, so
/// privacy mode does not mask it.
class SatsConverterCard extends StatefulWidget {
  final double? currentPrice;
  final FiatCurrency currency;

  const SatsConverterCard({
    super.key,
    required this.currentPrice,
    required this.currency,
  });

  @override
  State<SatsConverterCard> createState() => _SatsConverterCardState();
}

class _SatsConverterCardState extends State<SatsConverterCard> {
  static const _quickAmounts = ['0.001', '0.01', '0.1', '1'];

  final _controller = TextEditingController(text: '0.01');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final cs = theme.colorScheme;

    final bitcoin = InsightsFormat.parseBitcoin(_controller.text);
    final price = widget.currentPrice;
    final sats = bitcoin == null ? null : InsightsFormat.sats(bitcoin);
    final worth = bitcoin == null || price == null
        ? null
        : InsightsFormat.fiat(bitcoin * price, widget.currency);

    return InsightsCard(
      icon: Icons.swap_horiz_rounded,
      title: l10n.insightsSatsTitle,
      description: l10n.insightsSatsIntro,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            style: AppThemes.mono(16, cs.onSurface, fontWeight: FontWeight.w500),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.insightsSatsBitcoinLabel,
              prefixText: '\u20BF ',
              prefixStyle: AppThemes.mono(
                16,
                AppThemes.primaryTextColor(context),
                fontWeight: FontWeight.w600,
              ),
              suffixText: 'BTC',
            ),
          ),
          SizedBox(height: context.spacing.lg),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: InsightsStat(
                    label: l10n.insightsSatsLabel,
                    value: sats ?? '\u2014',
                  ),
                ),
                Container(
                  width: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  color: cs.outline,
                ),
                Expanded(
                  child: InsightsStat(
                    label: l10n.insightsSatsFiatLabel,
                    value: worth ?? '\u2014',
                    valueColor: worth == null
                        ? cs.onSurfaceVariant
                        : AppThemes.primaryTextColor(context),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: context.spacing.lg),
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: l10n.insightsSatsQuick,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final amount in _quickAmounts)
                  _QuickAmountChip(
                    amount: amount,
                    selected: _controller.text == amount,
                    onTap: () => setState(() {
                      _controller.text = amount;
                    }),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.insightsSatsAtPrice(
              InsightsFormat.priceOrUnknown(price, widget.currency),
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAmountChip extends StatelessWidget {
  final String amount;
  final bool selected;
  final VoidCallback onTap;

  const _QuickAmountChip({
    required this.amount,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.theme.colorScheme;
    final accent = AppThemes.primaryTextColor(context);

    return Material(
      color: selected
          ? AppThemes.primary.withValues(alpha: 0.16)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(context.radii.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.radii.sm),
        child: SizedBox(
          height: 40,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(context.radii.sm),
              border: Border.all(
                color: selected ? accent.withValues(alpha: 0.4) : cs.outline,
              ),
            ),
            // widthFactor keeps the chip as wide as its label instead of
            // stretching to the card, which is what an aligned Container does
            // inside a Wrap.
            child: Center(
              widthFactor: 1,
              child: Text(
                '\u20BF$amount',
                textDirection: TextDirection.ltr,
                style: AppThemes.mono(
                  12,
                  selected ? accent : cs.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
