import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';

/// The small figure above each white-paper concept.
///
/// The artwork is the mockup's diagram, drawn in a fixed 320 × 164 coordinate
/// space and scaled to the column it sits in. Keeping one coordinate space is
/// what makes the six figures share a rhythm: arrows, labels and boxes line up
/// across the grid even though the cards have different heights.
class WhitepaperDiagram extends StatelessWidget {
  final int concept;
  final bool technical;

  const WhitepaperDiagram({
    super.key,
    required this.concept,
    required this.technical,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.theme.colorScheme;

    return AspectRatio(
      aspectRatio: 320 / 164,
      child: CustomPaint(
        painter: _WhitepaperDiagramPainter(
          concept: concept,
          technical: technical,
          brand: AppThemes.primary,
          brandText: AppThemes.primaryTextColor(context),
          text: cs.onSurface,
          muted: cs.onSurfaceVariant,
          positive: AppThemes.positiveColor(context),
          negative: AppThemes.negativeColor(context),
          // The plates sit on the card, not on the page: a faint ink/paper tint
          // lifts them out of the card without a second border weight.
          surface2: AppThemes.raised(context, 0.05),
          hairline: AppThemes.hairline(context, 0.9),
        ),
      ),
    );
  }
}

class _WhitepaperDiagramPainter extends CustomPainter {
  final int concept;
  final bool technical;
  final Color brand;
  final Color brandText;
  final Color text;
  final Color muted;
  final Color positive;
  final Color negative;
  final Color surface2;
  final Color hairline;

  const _WhitepaperDiagramPainter({
    required this.concept,
    required this.technical,
    required this.brand,
    required this.brandText,
    required this.text,
    required this.muted,
    required this.positive,
    required this.negative,
    required this.surface2,
    required this.hairline,
  });

  static const double _width = 320;
  static const double _height = 164;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    canvas.save();
    canvas.scale(size.width / _width, size.height / _height);
    switch (concept) {
      case 0:
        _keyDiagram(canvas);
      case 1:
        _chainDiagram(canvas);
      case 2:
        _workDiagram(canvas);
      case 3:
        _changeDiagram(canvas);
      case 4:
        _privacyDiagram(canvas);
      case 5:
        _confidenceDiagram(canvas);
    }
    canvas.restore();
  }

  void _keyDiagram(Canvas canvas) {
    final stroke = Paint()
      ..color = brand
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(const Offset(47, 72), 12, stroke);
    canvas.drawLine(const Offset(59, 72), const Offset(84, 72), stroke);
    canvas.drawLine(const Offset(76, 72), const Offset(76, 81), stroke);
    canvas.drawLine(const Offset(68, 72), const Offset(68, 78), stroke);
    _arrow(canvas, const Offset(97, 72), const Offset(125, 72), brand);

    _rect(
      canvas,
      const Rect.fromLTWH(136, 43, 79, 59),
      fill: surface2,
      stroke: hairline,
      radius: 5,
    );
    final signature = Paint()
      ..color = brand
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawLine(const Offset(150, 59), const Offset(200, 59), signature);
    canvas.drawLine(const Offset(150, 69), const Offset(185, 69), signature);
    final squiggle = Path()
      ..moveTo(150, 86)
      ..lineTo(158, 79)
      ..lineTo(166, 85)
      ..lineTo(178, 75);
    canvas.drawPath(squiggle, signature);

    _arrow(canvas, const Offset(226, 72), const Offset(250, 72), positive);

    canvas.drawCircle(
      const Offset(276, 72),
      17,
      Paint()..color = positive.withValues(alpha: 0.10),
    );
    canvas.drawCircle(
      const Offset(276, 72),
      17,
      Paint()
        ..color = positive
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    final check = Path()
      ..moveTo(268, 72)
      ..lineTo(274, 78)
      ..lineTo(285, 65);
    canvas.drawPath(
      check,
      Paint()
        ..color = positive
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    _text(canvas, _keyLabel(technical), 58, 124);
    _text(canvas, technical ? 'Signature' : 'Signed payment', 175, 124);
    _text(canvas, technical ? 'Verify' : 'Checked', 276, 124);
  }

  String _keyLabel(bool technical) => technical ? 'Private key' : 'Your key';

  void _chainDiagram(Canvas canvas) {
    const xs = [20.0, 124.0, 228.0];
    for (var i = 0; i < xs.length; i++) {
      final x = xs[i];
      final active = i == 2;
      _rect(
        canvas,
        Rect.fromLTWH(x, 42, 72, 78),
        fill: active ? brand.withValues(alpha: 0.10) : surface2,
        stroke: active ? brand.withValues(alpha: 0.6) : hairline,
        radius: 5,
      );
      _text(
        canvas,
        technical ? 'Block ${i + 1}' : 'Page ${i + 1}',
        x + 36,
        65,
        color: text,
      );
      final lines = Paint()
        ..color = muted
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      canvas.drawLine(Offset(x + 14, 79), Offset(x + 58, 79), lines);
      canvas.drawLine(Offset(x + 14, 88), Offset(x + 58, 88), lines);
      canvas.drawLine(Offset(x + 14, 97), Offset(x + 42, 97), lines);
      if (i < 2) {
        _arrow(canvas, Offset(x + 98, 82), Offset(x + 75, 82), brand);
      }
    }
    _text(
      canvas,
      technical ? 'Hash pointers bind the history' : 'Every page points back',
      160,
      145,
      color: muted,
    );
  }

  void _workDiagram(Canvas canvas) {
    const hashes = ['8f3a…', 'c912…', '0000…'];
    for (var i = 0; i < hashes.length; i++) {
      final valid = i == 2;
      final y = 22.0 + i * 37;
      _rect(
        canvas,
        Rect.fromLTWH(26, y, 119, 28),
        fill: valid ? positive.withValues(alpha: 0.10) : surface2,
        stroke: valid ? positive.withValues(alpha: 0.6) : hairline,
        radius: 4,
      );
      _text(
        canvas,
        hashes[i],
        38,
        40 + i * 37,
        color: valid ? positive : muted,
        align: _TextAnchor.start,
      );
      final markY = 40.0 + i * 37 - 4;
      if (valid) {
        final check = Path()
          ..moveTo(120, markY)
          ..lineTo(125, markY + 5)
          ..lineTo(134, markY - 5);
        canvas.drawPath(
          check,
          Paint()
            ..color = positive
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
      } else {
        final cross = Paint()
          ..color = negative
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(121.0, markY), Offset(131.0, markY + 9), cross);
        canvas.drawLine(Offset(131.0, markY), Offset(121.0, markY + 9), cross);
      }
    }

    _arrow(canvas, const Offset(153, 110), const Offset(182, 110), positive);

    _rect(
      canvas,
      const Rect.fromLTWH(196, 52, 98, 67),
      fill: brand.withValues(alpha: 0.10),
      stroke: brand.withValues(alpha: 0.6),
      radius: 5,
    );
    _text(
      canvas,
      technical ? 'Valid PoW' : 'New block',
      245,
      79,
      color: brandText,
      size: 12,
    );
    _text(
      canvas,
      technical ? 'Hash ≤ target' : 'Winning guess',
      245,
      99,
      color: muted,
      size: 10,
    );
    _text(
      canvas,
      technical
          ? 'Illustrative hashes · target varies'
          : 'Lots of attempts, one valid result',
      160,
      145,
      color: muted,
      size: 10,
    );
  }

  void _changeDiagram(Canvas canvas) {
    _rect(
      canvas,
      const Rect.fromLTWH(18, 56, 94, 53),
      fill: surface2,
      stroke: hairline,
      radius: 5,
    );
    _text(canvas, technical ? 'Input' : 'Your wallet', 65, 76, color: text);
    _text(canvas, '1.0 BTC', 65, 95, color: brandText, size: 12);

    final flow = Paint()
      ..color = brand
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final branch = Path()
      ..moveTo(113, 82)
      ..lineTo(151, 82)
      ..lineTo(151, 46)
      ..lineTo(187, 46)
      ..moveTo(151, 82)
      ..lineTo(151, 122)
      ..lineTo(187, 122);
    canvas.drawPath(branch, flow);
    _arrowHead(canvas, const Offset(187, 46), const Offset(1, 0), brand);
    _arrowHead(canvas, const Offset(187, 122), const Offset(1, 0), brand);

    final outputs = [
      (y: 21.0, name: technical ? 'Payment output' : 'To your friend'),
      (y: 98.0, name: technical ? 'Change output' : 'Back to you'),
    ];
    for (final output in outputs) {
      _rect(
        canvas,
        Rect.fromLTWH(195, output.y, 108, 49),
        fill: brand.withValues(alpha: 0.10),
        stroke: brand.withValues(alpha: 0.6),
        radius: 5,
      );
      _text(canvas, output.name, 249, output.y + 19, color: text, size: 10);
      _text(
        canvas,
        output.y == 21 ? '0.6 BTC' : '0.4 BTC',
        249,
        output.y + 36,
        color: brandText,
        size: 12,
      );
    }
    _text(canvas, 'Fees omitted', 65, 134, color: muted, size: 9);
  }

  void _privacyDiagram(Canvas canvas) {
    canvas.drawCircle(const Offset(58, 69), 24, Paint()..color = surface2);
    canvas.drawCircle(
      const Offset(58, 69),
      24,
      Paint()
        ..color = hairline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    _text(canvas, '?', 58, 75, color: muted, size: 22);

    _dashedLine(canvas, const Offset(87, 69), const Offset(123, 69), muted);

    final keys = [
      (x: 151.0, y: 40.0, label: 'Key A'),
      (x: 258.0, y: 40.0, label: 'Key B'),
      (x: 204.0, y: 104.0, label: 'Key C'),
    ];
    for (final key in keys) {
      _rect(
        canvas,
        Rect.fromLTWH(key.x - 31, key.y - 16, 62, 32),
        fill: brand.withValues(alpha: 0.10),
        stroke: brand.withValues(alpha: 0.6),
        radius: 4,
      );
      _text(canvas, key.label, key.x, key.y + 4, color: text);
    }

    final links = Paint()
      ..color = brand
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawLine(const Offset(184, 40), const Offset(222, 40), links);
    canvas.drawLine(const Offset(159, 57), const Offset(189, 87), links);
    canvas.drawLine(const Offset(248, 57), const Offset(218, 87), links);

    _text(canvas, 'Identity?', 58, 116, color: muted, size: 10);
    _text(
      canvas,
      technical ? 'Observable transaction graph' : 'Visible payment links',
      204,
      145,
      color: muted,
      size: 10,
    );
  }

  void _confidenceDiagram(Canvas canvas) {
    const xs = [28.0, 96.0, 164.0, 232.0];
    for (var i = 0; i < xs.length; i++) {
      final x = xs[i];
      final first = i == 0;
      _rect(
        canvas,
        Rect.fromLTWH(x, 40, 50, 45),
        fill: (first ? brand : positive).withValues(alpha: 0.10),
        stroke: (first ? brand : positive).withValues(alpha: 0.6),
        radius: 4,
      );
      _text(
        canvas,
        first ? 'Tx' : '+$i',
        x + 25,
        67,
        color: first ? brandText : positive,
      );
      if (i < 3) {
        _arrow(canvas, Offset(x + 52, 63), Offset(x + 65, 63), muted);
      }
    }
    _arrow(canvas, const Offset(30, 112), const Offset(280, 112), positive);
    _text(
      canvas,
      technical ? 'Increasing cumulative work' : 'Growing confidence →',
      160,
      134,
      color: text,
    );
    _text(
      canvas,
      technical
          ? 'Probabilistic, not absolute finality'
          : 'Harder to undo, never a guarantee',
      160,
      153,
      color: muted,
      size: 10,
    );
  }

  void _rect(
    Canvas canvas,
    Rect rect, {
    Color? fill,
    Color? stroke,
    double radius = 0,
  }) {
    final r = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    if (fill != null) {
      canvas.drawRRect(r, Paint()..color = fill);
    }
    if (stroke != null) {
      canvas.drawRRect(
        r,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
  }

  void _arrow(
    Canvas canvas,
    Offset from,
    Offset to,
    Color color, {
    double width = 2,
  }) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(from, to, paint);

    final delta = to - from;
    final distance = delta.distance;
    if (distance == 0) return;
    _arrowHead(canvas, to, delta / distance, color);
  }

  void _arrowHead(Canvas canvas, Offset tip, Offset direction, Color color) {
    final normal = Offset(-direction.dy, direction.dx);
    final base = tip - direction * 6;
    final head = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(base.dx + normal.dx * 3, base.dy + normal.dy * 3)
      ..lineTo(base.dx - normal.dx * 3, base.dy - normal.dy * 3)
      ..close();
    canvas.drawPath(head, Paint()..color = color);
  }

  void _dashedLine(Canvas canvas, Offset from, Offset to, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    final delta = to - from;
    final distance = delta.distance;
    if (distance == 0) return;
    final direction = delta / distance;
    const dash = 4.0;
    const gap = 4.0;
    var travelled = 0.0;
    while (travelled < distance) {
      final end = math.min(travelled + dash, distance);
      canvas.drawLine(
        from + direction * travelled,
        from + direction * end,
        paint,
      );
      travelled += dash + gap;
    }
  }

  void _text(
    Canvas canvas,
    String value,
    double x,
    double baseline, {
    Color? color,
    double size = 11,
    _TextAnchor align = _TextAnchor.middle,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: color ?? text,
          fontFamily: AppThemes.monoFontFamily,
          fontFamilyFallback: AppThemes.fontFamilyFallback,
          fontSize: size,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: switch (align) {
        _TextAnchor.start => TextAlign.left,
        _TextAnchor.middle => TextAlign.center,
      },
    )..layout();
    final dx = switch (align) {
      _TextAnchor.start => x,
      _TextAnchor.middle => x - painter.width / 2,
    };
    painter.paint(canvas, Offset(dx, baseline - painter.height * 0.82));
  }

  @override
  bool shouldRepaint(covariant _WhitepaperDiagramPainter oldDelegate) {
    return oldDelegate.concept != concept ||
        oldDelegate.technical != technical ||
        oldDelegate.brand != brand ||
        oldDelegate.brandText != brandText ||
        oldDelegate.text != text ||
        oldDelegate.muted != muted ||
        oldDelegate.positive != positive ||
        oldDelegate.negative != negative ||
        oldDelegate.surface2 != surface2 ||
        oldDelegate.hairline != hairline;
  }
}

enum _TextAnchor { start, middle }
