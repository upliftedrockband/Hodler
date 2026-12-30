import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';

/// The two-hop Lightning payment figure: Alice pays a shop through a relay.
///
/// The canvas is the mockup's fixed 560 × 200 drawing, scaled down to the card
/// width. The flow stays left-to-right inside right-to-left layouts because the
/// arrows describe a payment path, not reading order. Labels are drawn back up
/// toward their authored size when the card is narrow, so a phone never gets
/// 7px node detail lines.
class LightningRoutingDiagram extends StatelessWidget {
  final String alice;
  final String relay;
  final String shop;
  final String aliceDetail;
  final String relayDetail;
  final String shopDetail;
  final String firstHop;
  final String secondHop;
  final String note;
  final String caption;
  final String semanticLabel;

  const LightningRoutingDiagram({
    super.key,
    required this.alice,
    required this.relay,
    required this.shop,
    required this.aliceDetail,
    required this.relayDetail,
    required this.shopDetail,
    required this.firstHop,
    required this.secondHop,
    required this.note,
    required this.caption,
    required this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;

    return Semantics(
      image: true,
      label: semanticLabel,
      child: Container(
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(context.radii.md),
          border: Border.all(color: AppThemes.hairline(context, 0.8)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: AspectRatio(
                aspectRatio: 560 / 178,
                child: CustomPaint(
                  painter: _RoutingPainter(
                    alice: alice,
                    relay: relay,
                    shop: shop,
                    aliceDetail: aliceDetail,
                    relayDetail: relayDetail,
                    shopDetail: shopDetail,
                    firstHop: firstHop,
                    secondHop: secondHop,
                    brand: AppThemes.primary,
                    brandText: AppThemes.primaryTextColor(context),
                    text: cs.onSurface,
                    muted: cs.onSurfaceVariant,
                    surface2: AppThemes.raised(context, 0.05),
                    hairline: AppThemes.hairline(context, 0.9),
                  ),
                ),
              ),
            ),
            // The routing note is a sentence, not geometry: set it as text so
            // it can wrap on a phone instead of being scaled into the drawing.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 14),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  note,
                  textAlign: TextAlign.center,
                  style: AppThemes.mono(
                    11,
                    cs.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppThemes.hairline(context, 0.8)),
                ),
              ),
              child: Text(
                caption,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  height: 24 / 12,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoutingPainter extends CustomPainter {
  final String alice;
  final String relay;
  final String shop;
  final String aliceDetail;
  final String relayDetail;
  final String shopDetail;
  final String firstHop;
  final String secondHop;
  final Color brand;
  final Color brandText;
  final Color text;
  final Color muted;
  final Color surface2;
  final Color hairline;

  const _RoutingPainter({
    required this.alice,
    required this.relay,
    required this.shop,
    required this.aliceDetail,
    required this.relayDetail,
    required this.shopDetail,
    required this.firstHop,
    required this.secondHop,
    required this.brand,
    required this.brandText,
    required this.text,
    required this.muted,
    required this.surface2,
    required this.hairline,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    canvas.save();
    canvas.scale(size.width / 560, size.height / 178);

    // The figure keeps its 560 × 178 proportions, so a narrow column would
    // shrink its labels to an unreadable size. Text is drawn back up toward
    // its authored size while the geometry keeps scaling.
    final labelScale = (560 / size.width).clamp(1.0, 1.5);

    final flow = Paint()
      ..color = brand
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(109, 83), const Offset(220, 83), flow);
    canvas.drawLine(const Offset(340, 83), const Offset(451, 83), flow);
    _arrowHead(canvas, const Offset(220, 83), const Offset(1, 0), brand);
    _arrowHead(canvas, const Offset(451, 83), const Offset(1, 0), brand);

    _node(canvas, 70, alice, aliceDetail, highlighted: true, scale: labelScale);
    _node(canvas, 280, relay, relayDetail, highlighted: false, scale: labelScale);
    _node(canvas, 490, shop, shopDetail, highlighted: true, scale: labelScale);

    _text(canvas, firstHop, 170, 53, color: brandText, scale: labelScale);
    _text(canvas, secondHop, 390, 53, color: brandText, scale: labelScale);

    canvas.restore();
  }

  void _node(
    Canvas canvas,
    double x,
    String name,
    String detail, {
    required bool highlighted,
    required double scale,
  }) {
    canvas.drawCircle(
      Offset(x, 83),
      37,
      Paint()..color = highlighted ? brand.withValues(alpha: 0.08) : surface2,
    );
    canvas.drawCircle(
      Offset(x, 83),
      37,
      Paint()
        ..color = highlighted ? brand.withValues(alpha: 0.75) : hairline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final bolt = Path()
      ..moveTo(x + 5, 62)
      ..lineTo(x - 9, 85)
      ..lineTo(x + 2, 85)
      ..lineTo(x - 5, 104)
      ..lineTo(x + 11, 79)
      ..lineTo(x, 79)
      ..close();
    canvas.drawPath(bolt, Paint()..color = brand);

    _text(canvas, name, x, 141, color: text, size: 14, scale: scale);
    _text(canvas, detail, x, 163, color: muted, size: 11, scale: scale);
  }

  void _arrowHead(Canvas canvas, Offset tip, Offset direction, Color color) {
    final normal = Offset(-direction.dy, direction.dx);
    final base = tip - direction * 7;
    final head = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(base.dx + normal.dx * 3.5, base.dy + normal.dy * 3.5)
      ..lineTo(base.dx - normal.dx * 3.5, base.dy - normal.dy * 3.5)
      ..close();
    canvas.drawPath(head, Paint()..color = color);
  }

  void _text(
    Canvas canvas,
    String value,
    double x,
    double baseline, {
    required Color color,
    double size = 11,
    double scale = 1,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: color,
          fontFamily: AppThemes.monoFontFamily,
          fontFamilyFallback: AppThemes.fontFamilyFallback,
          fontSize: size * scale,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    painter.paint(
      canvas,
      Offset(x - painter.width / 2, baseline - painter.height * 0.82),
    );
  }

  @override
  bool shouldRepaint(covariant _RoutingPainter oldDelegate) {
    return oldDelegate.alice != alice ||
        oldDelegate.relay != relay ||
        oldDelegate.shop != shop ||
        oldDelegate.aliceDetail != aliceDetail ||
        oldDelegate.relayDetail != relayDetail ||
        oldDelegate.shopDetail != shopDetail ||
        oldDelegate.firstHop != firstHop ||
        oldDelegate.secondHop != secondHop ||
        oldDelegate.brand != brand ||
        oldDelegate.brandText != brandText ||
        oldDelegate.text != text ||
        oldDelegate.muted != muted ||
        oldDelegate.surface2 != surface2 ||
        oldDelegate.hairline != hairline;
  }
}
