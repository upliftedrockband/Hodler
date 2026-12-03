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

  /// Below this much content width the two result plates stack: side by side
  /// they would each be narrower than a long figure, and money is never
  /// truncated.
  static const _plateRowMinWidth = 380.0;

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

    // "EUR value" when the instance reports a currency, plain "Value" before
    // the summary arrives and the code is still unknown.
    final fiatLabel = widget.currency == FiatCurrency.none
        ? l10n.insightsSatsFiatLabel
        : l10n.insightsSatsFiatLabelCurrency(widget.currency.code);

    final padding = InsightsCard.paddingFor(context);

    return InsightsCard(
      icon: Icons.swap_horiz_rounded,
      title: l10n.insightsSatsTitle,
      description: l10n.insightsSatsIntro,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: context.spacing.sm),
              _ConverterLabel(l10n.insightsSatsBitcoinLabel),
              SizedBox(height: context.spacing.sm),
              Semantics(
                label: l10n.insightsSatsBitcoinLabel,
                child: TextField(
                  controller: _controller,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  style: AppThemes.mono(
                    20,
                    cs.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    fillColor: _wellColor(context),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    prefixText: '\u20BF ',
                    prefixStyle: AppThemes.mono(
                      18,
                      AppThemes.primaryTextColor(context),
                      fontWeight: FontWeight.w600,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.radii.md),
                      borderSide: BorderSide(color: cs.outline),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(context.radii.md),
                      borderSide: const BorderSide(
                        color: AppThemes.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: context.spacing.lg),
              InsightsCardContent(
                padding: padding,
                builder: (context, width) {
                  final satsPlate = _ConverterPlate(
                    label: l10n.insightsSatsLabel,
                    value: sats ?? '\u2014',
                    valueColor: sats == null ? cs.onSurfaceVariant : null,
                  );
                  final fiatPlate = _ConverterPlate(
                    label: fiatLabel,
                    value: worth ?? '\u2014',
                    valueColor: worth == null
                        ? cs.onSurfaceVariant
                        : AppThemes.positiveColor(context),
                  );

                  if (width < _plateRowMinWidth) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        satsPlate,
                        SizedBox(height: context.spacing.sm),
                        fiatPlate,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: satsPlate),
                      SizedBox(width: context.spacing.lg),
                      Expanded(child: fiatPlate),
                    ],
                  );
                },
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(top: context.spacing.lg),
            child: Semantics(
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
          ),
        ],
      ),
    );
  }

}

/// The recessed surface shared by the input and the two result plates. It
/// reads as a well cut into the glass card rather than a second card.
Color _wellColor(BuildContext context) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return Colors.black.withValues(alpha: isDark ? 0.24 : 0.03);
}

/// The small uppercase label that sits above the input and inside each plate.
class _ConverterLabel extends StatelessWidget {
  final String text;

  const _ConverterLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Text(
      text.toUpperCase(),
      style: theme.textTheme.labelSmall?.copyWith(
        fontSize: 10,
        letterSpacing: 1.1,
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// One result well: a caption over the figure it names.
class _ConverterPlate extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _ConverterPlate({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: _wellColor(context),
        borderRadius: BorderRadius.circular(context.radii.md),
        border: Border.all(color: cs.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _ConverterLabel(label),
          SizedBox(height: context.spacing.sm),
          // Long fiat figures (HUF, RON) still fit a narrow plate by scaling
          // down instead of ellipsizing a number.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              textDirection: TextDirection.ltr,
              maxLines: 1,
              softWrap: false,
              style: AppThemes.mono(
                20,
                valueColor ?? cs.onSurface,
                fontWeight: FontWeight.w600,
              ),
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
