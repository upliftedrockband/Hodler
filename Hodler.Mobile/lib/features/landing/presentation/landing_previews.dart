import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/privacy.dart';
import 'package:hodler/features/landing/presentation/landing_style.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart' as intl;

/// Illustrative portfolio card used in the hero. All figures are synthetic and
/// labelled as such beside the card; the landing never presents them as live.
class PortfolioSnapshotCard extends StatelessWidget {
  const PortfolioSnapshotCard({super.key, required this.hidden});

  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = MediaQuery.sizeOf(context).width < 360;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 430),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: LandingDecor.panel(
          radius: 22,
          overImage: true,
          lifted: true,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  l10n.portfolioTitle.toUpperCase(),
                  style: LandingText.label.copyWith(
                    color: LandingPalette.text.withValues(alpha: 0.7),
                  ),
                ),
                const Spacer(),
                const LandingPill(label: 'EUR', textDirection: TextDirection.ltr),
              ],
            ),
            const SizedBox(height: 18),
            PrivacyText(
              '0.84213000 BTC',
              hidden: hidden,
              style: LandingText.mono(
                27,
                letterSpacing: -0.6,
                weight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                Flexible(
                  child: PrivacyText(
                    '€ 74,208.65',
                    hidden: hidden,
                    textDirection: TextDirection.ltr,
                    style: LandingText.small.copyWith(
                      fontSize: 14,
                      color: LandingPalette.text.withValues(alpha: 0.64),
                    ),
                  ),
                ),
                if (!hidden) ...[
                  const SizedBox(width: 12),
                  LandingPill(
                    label: '4.2% ${l10n.landingYtd}',
                    color: LandingPalette.positive,
                    icon: Icons.north_east,
                    textDirection: TextDirection.ltr,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 18),
            if (hidden)
              const PrivacyPlaceholder(height: 96)
            else
              const RepaintBoundary(child: _Sparkline(height: 96)),
            const SizedBox(height: 16),
            const LandingRule(),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _MiniMetric(
                    label: l10n.landingAvgCost,
                    value: '€ 61,204',
                    hidden: hidden,
                  ),
                ),
                const _MetricDivider(),
                Expanded(
                  child: _MiniMetric(
                    label: l10n.landingTaxFree,
                    value: '€ 12,840',
                    hidden: hidden,
                  ),
                ),
                if (!narrow) ...[
                  const _MetricDivider(),
                  Expanded(
                    child: _MiniMetric(
                      label: l10n.landingWallets,
                      value: '3',
                      hidden: hidden,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.label,
    required this.value,
    required this.hidden,
  });

  final String label;
  final String value;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: LandingText.label.copyWith(
            fontSize: 10.5,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 5),
        PrivacyText(
          value,
          hidden: hidden,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textDirection: TextDirection.ltr,
          style: LandingText.mono(12.5),
        ),
      ],
    );
  }
}

class _MetricDivider extends StatelessWidget {
  const _MetricDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      margin: const EdgeInsets.symmetric(horizontal: 14),
      color: LandingPalette.hairline,
    );
  }
}

/// Portfolio dashboard preview for the first feature chapter.
class DashboardPreviewCard extends StatelessWidget {
  const DashboardPreviewCard({super.key, required this.hidden});

  final bool hidden;

  static const _years = ['2020', '2021', '2022', '2023', '2024', '2025'];
  static const _values = [18400.0, 42900.0, -21300.0, 31700.0, 58200.0, 13004.0];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: LandingDecor.panel(radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                l10n.portfolioTitle,
                style: const TextStyle(
                  fontFamily: AppThemes.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: LandingPalette.text,
                ),
              ),
              const Spacer(),
              const LandingPill(label: 'EUR', textDirection: TextDirection.ltr),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            l10n.yearlyPerformance,
            style: const TextStyle(
              fontFamily: AppThemes.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: LandingPalette.text,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 176,
            child: hidden
                ? const PrivacyPlaceholder(height: 176)
                : Directionality(
                    textDirection: TextDirection.ltr,
                    child: Column(
                      children: [
                        Expanded(
                          child: CustomPaint(
                            size: const Size(double.infinity, 158),
                            painter: _YearlyBarsPainter(
                              years: _years,
                              values: _values,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: _years
                              .map(
                                (year) => Expanded(
                                  child: Text(
                                    year,
                                    textAlign: TextAlign.center,
                                    style: LandingText.small.copyWith(
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 20),
          const LandingRule(),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: _PreviewMetric(
                  label: l10n.totalPL,
                  value: '+€ 13,004.22',
                  suffix: '+21.2%',
                  hidden: hidden,
                  positive: true,
                ),
              ),
              Expanded(
                child: _PreviewMetric(
                  label: l10n.avgBtcPrice,
                  value: '€ 61,204',
                  hidden: hidden,
                ),
              ),
            ],
          ),
          const LandingRule(),
          Row(
            children: [
              Expanded(
                child: _PreviewMetric(
                  label: l10n.netInvested,
                  value: '€ 61,204',
                  hidden: hidden,
                ),
              ),
              Expanded(
                child: _PreviewMetric(
                  label: l10n.taxFreeAmount,
                  value: '€ 12,840',
                  hidden: hidden,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewMetric extends StatelessWidget {
  const _PreviewMetric({
    required this.label,
    required this.value,
    required this.hidden,
    this.suffix,
    this.positive = false,
  });

  final String label;
  final String value;
  final String? suffix;
  final bool hidden;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: LandingText.label.copyWith(fontSize: 10.5, letterSpacing: 0.7),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Flexible(
                child: PrivacyText(
                  value,
                  hidden: hidden,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  style: LandingText.mono(
                    14,
                    color: positive
                        ? LandingPalette.positive
                        : LandingPalette.text,
                  ),
                ),
              ),
              if (!hidden && suffix != null) ...[
                const SizedBox(width: 7),
                Text(
                  suffix!,
                  textDirection: TextDirection.ltr,
                  style: LandingText.small.copyWith(
                    fontSize: 11,
                    color: LandingPalette.positive,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Filterable ledger preview for the second feature chapter.
class LedgerPreviewCard extends StatelessWidget {
  const LedgerPreviewCard({super.key, required this.hidden});

  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    String date(int month, int day) =>
        intl.DateFormat.yMMMd(locale).format(DateTime(2025, month, day));

    final rows = <Widget>[
      _LedgerRow(
        icon: Icons.south_west,
        iconColor: LandingPalette.positive,
        title: '${l10n.buy} BTC',
        subtitle: 'Kraken · ${date(11, 12)}',
        amount: '+€ 1,024.80',
        bitcoin: '0.0125 BTC',
        hidden: hidden,
      ),
      _LedgerRow(
        icon: Icons.north_east,
        iconColor: LandingPalette.negative,
        title: '${l10n.sell} BTC',
        subtitle: 'Manual · ${date(11, 3)}',
        amount: '−€ 328.10',
        bitcoin: '0.0040 BTC',
        hidden: hidden,
      ),
      _LedgerRow(
        icon: Icons.call_received,
        iconColor: LandingPalette.muted,
        title: '${l10n.received} BTC',
        subtitle: 'Coldcard · ${date(10, 28)}',
        amount: '€ 22,611.40',
        bitcoin: '0.2500 BTC',
        badge: l10n.watchOnly,
        hidden: hidden,
      ),
      _LedgerRow(
        icon: Icons.south_west,
        iconColor: LandingPalette.positive,
        title: '${l10n.buy} BTC',
        subtitle: 'Bitpanda · ${date(9, 2)}',
        amount: '+€ 6,540.00',
        bitcoin: '0.0800 BTC',
        hidden: hidden,
      ),
    ];

    return Container(
      width: double.infinity,
      decoration: LandingDecor.panel(radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
            child: Row(
              children: [
                Text(
                  l10n.transactions,
                  style: const TextStyle(
                    fontFamily: AppThemes.fontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: LandingPalette.text,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 22, 6),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                LandingPill(
                  label: l10n.all,
                  color: LandingPalette.accent,
                ),
                LandingPill(label: '2025'),
                LandingPill(label: 'Kraken'),
              ],
            ),
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 22, endIndent: 22),
            rows[i],
          ],
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
            child: Row(
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 14,
                  color: LandingPalette.muted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.landingFeature2Point2,
                    style: LandingText.small.copyWith(fontSize: 11.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LedgerRow extends StatelessWidget {
  const _LedgerRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.bitcoin,
    required this.hidden,
    this.badge,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String amount;
  final String bitcoin;
  final bool hidden;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.05),
              border: Border.all(color: LandingPalette.hairline),
            ),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppThemes.fontFamily,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: LandingPalette.text,
                  ),
                ),
                const SizedBox(height: 3),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 180),
                      child: Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LandingText.small.copyWith(fontSize: 11),
                      ),
                    ),
                    if (badge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(color: LandingPalette.hairline),
                        ),
                        child: Text(
                          badge!,
                          style: LandingText.small.copyWith(
                            fontSize: 10,
                            color: LandingPalette.muted,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 92,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                PrivacyText(
                  amount,
                  hidden: hidden,
                  maxLines: 1,
                  textAlign: TextAlign.end,
                  textDirection: TextDirection.ltr,
                  style: LandingText.mono(12.5),
                ),
                const SizedBox(height: 3),
                PrivacyText(
                  bitcoin,
                  hidden: hidden,
                  maxLines: 1,
                  textAlign: TextAlign.end,
                  textDirection: TextDirection.ltr,
                  style: LandingText.small.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tax-free amount preview with a working privacy toggle and holding-period
/// selector. The numbers are illustrative; the interaction mirrors the app.
class TaxPreviewCard extends StatefulWidget {
  const TaxPreviewCard({
    super.key,
    required this.hidden,
    required this.onToggleHidden,
  });

  final bool hidden;
  final VoidCallback onToggleHidden;

  @override
  State<TaxPreviewCard> createState() => _TaxPreviewCardState();
}

class _TaxPreviewCardState extends State<TaxPreviewCard> {
  int _period = 1;

  static const _amounts = ['€ 74,208.65', '€ 12,840.20', '€ 0.00'];
  static const _percentages = ['100.0%', '17.3%', '0.0%'];
  static const _fills = [1.0, 0.173, 0.0];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final labels = [
      l10n.landingHoldingNone,
      l10n.landingHoldingOneYear,
      l10n.landingHoldingFiveYears,
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: LandingDecor.panel(radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.landingTaxFreeAmount.toUpperCase(),
                  style: LandingText.label.copyWith(
                    color: LandingPalette.text.withValues(alpha: 0.7),
                  ),
                ),
              ),
              IconButton(
                onPressed: widget.onToggleHidden,
                tooltip: l10n.landingPrivacyToggle,
                isSelected: widget.hidden,
                icon: const Icon(Icons.visibility_outlined, size: 18),
                selectedIcon:
                    const Icon(Icons.visibility_off_outlined, size: 18),
                style: IconButton.styleFrom(
                  foregroundColor: LandingPalette.text,
                  minimumSize: const Size(44, 44),
                  maximumSize: const Size(44, 44),
                  side: const BorderSide(color: LandingPalette.hairlineStrong),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  overlayColor: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: PrivacyText(
              _amounts[_period],
              key: ValueKey('amount-$_period-${widget.hidden}'),
              hidden: widget.hidden,
              textDirection: TextDirection.ltr,
              style: LandingText.mono(
                30,
                letterSpacing: -0.8,
                weight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 7),
          PrivacyText(
            '${_percentages[_period]} ${l10n.landingOfPortfolio}',
            hidden: widget.hidden,
            style: LandingText.small.copyWith(
              fontSize: 12,
              color: LandingPalette.text.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: SizedBox(
              height: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(color: Colors.white.withValues(alpha: 0.06)),
                  FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: widget.hidden ? 0 : _fills[_period],
                    child: Container(
                      decoration: BoxDecoration(
                        color: LandingPalette.accent,
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.landingHoldingPeriod.toUpperCase(),
            style: LandingText.label.copyWith(
              color: LandingPalette.text.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(labels.length, (index) {
              final selected = index == _period;
              return _PeriodButton(
                label: labels[index],
                selected: selected,
                onPressed: () => setState(() => _period = index),
              );
            }),
          ),
          const SizedBox(height: 22),
          const LandingRule(),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.touch_app_outlined,
                size: 15,
                color: LandingPalette.accent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.landingPrivacyDemo,
                  style: LandingText.small.copyWith(fontSize: 11.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PeriodButton extends StatelessWidget {
  const _PeriodButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? LandingPalette.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(100),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(100),
          child: Container(
            constraints: const BoxConstraints(minHeight: 42),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              border: Border.all(
                color: selected
                    ? LandingPalette.accent
                    : LandingPalette.hairlineStrong,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppThemes.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.2,
                color: selected
                    ? LandingPalette.accentInk
                    : LandingPalette.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Sparkline extends StatefulWidget {
  const _Sparkline({required this.height});

  final double height;

  @override
  State<_Sparkline> createState() => _SparklineState();
}

class _SparklineState extends State<_Sparkline>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: widget.height,
      child: AnimatedBuilder(
        animation: _progress,
        builder: (context, _) => CustomPaint(
          painter: _SparklinePainter(progress: _progress.value),
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({required this.progress});

  final double progress;

  static const _values = <double>[
    0.22, 0.30, 0.26, 0.37, 0.33, 0.46, 0.41, 0.54, 0.67, 0.58, 0.71, 0.86,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    const pad = 3.0;
    final width = size.width - pad * 2;
    final height = size.height - pad * 2;

    final gridPaint = Paint()
      ..color = LandingPalette.hairline
      ..strokeWidth = 1;
    for (final fraction in const [0.25, 0.5, 0.75]) {
      final y = pad + height * fraction;
      canvas.drawLine(Offset(pad, y), Offset(size.width - pad, y), gridPaint);
    }

    final points = List<Offset>.generate(_values.length, (index) {
      final x = pad + width * index / (_values.length - 1);
      final y = pad + height * (1 - _values[index]);
      return Offset(x, y);
    });
    final path = _smoothPath(points);
    final metric = path.computeMetrics().first;
    final drawn = metric.extractPath(0, metric.length * progress);
    if (drawn.getBounds().isEmpty) return;

    final area = Path.from(drawn)
      ..lineTo(points.last.dx, size.height - pad)
      ..lineTo(pad, size.height - pad)
      ..close();

    final areaPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, pad),
        Offset(0, size.height),
        [
          LandingPalette.accent.withValues(alpha: 0.22),
          LandingPalette.accent.withValues(alpha: 0.0),
        ],
      );
    canvas.drawPath(area, areaPaint);

    final linePaint = Paint()
      ..color = LandingPalette.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(drawn, linePaint);

    final tip = metric.getTangentForOffset(metric.length * progress)?.position;
    if (tip != null) {
      canvas.drawCircle(
        tip,
        4.6,
        Paint()..color = const Color(0xFF101012),
      );
      canvas.drawCircle(tip, 3, Paint()..color = LandingPalette.accent);
    }
  }

  Path _smoothPath(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = i == 0 ? points[i] : points[i - 1];
      final p1 = points[i];
      final p2 = points[i + 1];
      final p3 = i + 2 < points.length ? points[i + 2] : p2;
      final c1 = Offset(
        p1.dx + (p2.dx - p0.dx) / 6,
        p1.dy + (p2.dy - p0.dy) / 6,
      );
      final c2 = Offset(
        p2.dx - (p3.dx - p1.dx) / 6,
        p2.dy - (p3.dy - p1.dy) / 6,
      );
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _YearlyBarsPainter extends CustomPainter {
  _YearlyBarsPainter({
    required this.years,
    required this.values,
  });

  final List<String> years;
  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0 || values.isEmpty) return;

    const topInset = 26.0;
    const bottomInset = 6.0;
    final chartHeight = size.height - topInset - bottomInset;
    final zeroY = topInset + chartHeight * 0.72;
    final positiveHeight = chartHeight * 0.68;
    final negativeHeight = chartHeight * 0.24;
    final maxPositive = values.reduce((a, b) => a > b ? a : b);
    final maxNegative = values
        .where((value) => value < 0)
        .fold<double>(0, (max, value) => -value < max ? max : -value);
    final slot = size.width / values.length;
    final barWidth = slot * 0.42;

    final gridPaint = Paint()
      ..color = LandingPalette.hairline
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, zeroY), Offset(size.width, zeroY), gridPaint);

    for (var i = 0; i < values.length; i++) {
      final value = values[i];
      final centerX = slot * i + slot / 2;
      final isPositive = value >= 0;
      final ratio = isPositive
          ? (maxPositive == 0 ? 0 : value / maxPositive)
          : (maxNegative == 0 ? 0 : -value / maxNegative);
      final barHeight =
          (isPositive ? positiveHeight : negativeHeight) * ratio;
      final top = isPositive ? zeroY - barHeight : zeroY;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          centerX - barWidth / 2,
          top,
          barWidth,
          barHeight,
        ),
        const Radius.circular(4),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = isPositive
              ? LandingPalette.positive.withValues(alpha: 0.85)
              : LandingPalette.negative.withValues(alpha: 0.8),
      );
    }

  }

  @override
  bool shouldRepaint(covariant _YearlyBarsPainter oldDelegate) => false;
}
