import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/landing/presentation/landing_style.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The landing hero's animated stage.
///
/// The visual is the generated glass-coin render, not a redrawn symbol. The
/// scene moves around it: a slow 3D tilt and float, two orbiting light rings,
/// a moving specular sweep, drifting dust and the floating metric chips. The
/// image is bundled locally, so this still works on a self-hosted instance
/// with no network access and no WebGL dependency.
class Hero3DScene extends StatefulWidget {
  const Hero3DScene({
    super.key,
    this.scrollController,
    this.showChips = false,
    this.showPanel = true,
    this.embedded = false,
  });

  /// Optional page scroll, used for a very small depth-parallax offset.
  final ScrollController? scrollController;

  /// Whether the floating metric chips are drawn.
  final bool showChips;

  /// Whether the glass-coin panel is drawn.
  final bool showPanel;

  /// Embedded stages sit inside the copy column on narrow layouts.
  final bool embedded;

  @override
  State<Hero3DScene> createState() => _Hero3DSceneState();
}

class _Hero3DSceneState extends State<Hero3DScene>
    with SingleTickerProviderStateMixin {
  static const _cycle = Duration(seconds: 18);
  static const _asset = 'assets/images/landing/hero-3d.png';
  static const _fullLtr = 'assets/images/landing/hero-3d-full.jpg';
  static const _fullRtl = 'assets/images/landing/hero-3d-rtl.jpg';

  late final AnimationController _clock;
  final _pointer = ValueNotifier(Offset.zero);
  late final List<_Dust> _dust;
  bool _reduceMotion = false;
  bool _motionApplied = false;

  @override
  void initState() {
    super.initState();
    _clock = AnimationController(vsync: this, duration: _cycle);
    _dust = _buildDust();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (_motionApplied && reduce == _reduceMotion) return;
    _motionApplied = true;
    _reduceMotion = reduce;
    if (reduce) {
      _clock.stop();
      _clock.value = 0.12;
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    _pointer.dispose();
    super.dispose();
  }

  static List<_Dust> _buildDust() {
    final random = math.Random(29);
    return List.generate(32, (index) {
      return _Dust(
        x: random.nextDouble(),
        y: random.nextDouble(),
        radius: 0.5 + random.nextDouble() * 1.5,
        speed: 0.012 + random.nextDouble() * 0.05,
        phase: random.nextDouble() * math.pi * 2,
        warm: random.nextDouble() > 0.4,
      );
    });
  }

  void _onHover(PointerHoverEvent event, Size size) {
    if (_reduceMotion || size.isEmpty) return;
    _pointer.value = Offset(
      ((event.localPosition.dx / size.width) - 0.5) * 2,
      ((event.localPosition.dy / size.height) - 0.5) * 2,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final layout = LandingLayout.of(context);
    final scroll = widget.scrollController;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(
          constraints.maxWidth.isFinite ? constraints.maxWidth : 1200,
          constraints.maxHeight.isFinite ? constraints.maxHeight : 620,
        );
        final compact = size.width < 720;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final fullBleed =
            widget.showPanel &&
            !widget.embedded &&
            (!rtl || size.width >= 1500);
        final panel = _panelRect(size, rtl);
        final coinRect = fullBleed ? _coinRect(size, rtl) : panel;
        final listenable = Listenable.merge([_clock, _pointer, ?scroll]);

        return MouseRegion(
          onHover: (event) => _onHover(event, size),
          onExit: (_) => _pointer.value = Offset.zero,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: listenable,
              builder: (context, _) {
                final time = _clock.value;
                final pointer = _pointer.value;
                final scrollOffset = scroll != null && scroll.hasClients
                    ? scroll.offset.clamp(0.0, 700.0).toDouble()
                    : 0.0;
                final phase = time * math.pi * 2;
                final tiltY =
                    (_reduceMotion ? 0.03 : math.sin(phase) * 0.05) +
                    pointer.dx * 0.022;
                final tiltX =
                    (_reduceMotion ? 0.015 : math.cos(phase) * 0.025) +
                    pointer.dy * 0.016;
                final floatY = _reduceMotion ? 0.0 : math.sin(phase) * 6;
                final drift = Offset(
                  pointer.dx * 7,
                  pointer.dy * 4 + floatY - scrollOffset * 0.02,
                );

                final panelWidget = widget.embedded || (widget.showPanel && rtl)
                    ? _panel(
                        panel: panel,
                        tiltX: tiltX,
                        tiltY: tiltY,
                        drift: drift,
                        compact: compact,
                      )
                    : null;

                return Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    if (!widget.embedded)
                      Positioned.fill(
                        child: ExcludeSemantics(
                          child: CustomPaint(
                            painter: _StagePainter(
                              time: time,
                              pointer: pointer,
                              glowCenter: widget.showPanel
                                  ? panel.center
                                  : Offset(
                                      size.width * 0.8,
                                      size.height * 0.55,
                                    ),
                              glowRadius: widget.showPanel
                                  ? panel.width * 0.85
                                  : size.width * 0.6,
                              dust: _dust,
                              reduceMotion: _reduceMotion,
                              rtl: rtl,
                            ),
                          ),
                        ),
                      ),
                    if (fullBleed)
                      Positioned.fill(
                        child: ExcludeSemantics(
                          child: _fullBleedImage(
                            asset: rtl ? _fullRtl : _fullLtr,
                            tiltX: tiltX,
                            tiltY: tiltY,
                            drift: drift,
                          ),
                        ),
                      ),
                    ?panelWidget,
                    if (panelWidget != null)
                      Positioned.fromRect(
                        rect: panel,
                        child: ExcludeSemantics(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _PanelPainter(
                                time: time,
                                dust: _dust,
                                reduceMotion: _reduceMotion,
                                compact: compact,
                                embedded: widget.embedded,
                              ),
                            ),
                          ),
                        ),
                      )
                    else if (fullBleed)
                      Positioned.fromRect(
                        rect: coinRect,
                        child: ExcludeSemantics(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: _PanelPainter(
                                time: time,
                                dust: _dust,
                                reduceMotion: _reduceMotion,
                                compact: compact,
                                embedded: false,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (!compact && widget.showChips)
                      ..._chips(l10n, layout, coinRect, time, size),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Rect _panelRect(Size size, bool rtl) {
    if (widget.embedded) {
      return Rect.fromLTWH(0, 0, size.width, size.height);
    }
    final width = math.min(size.width * 0.42, 640.0);
    // The copy is on the inline-start side, so the visual takes the other
    // side: right in LTR, left in RTL.
    return Rect.fromLTWH(rtl ? 0 : size.width - width, 0, width, size.height);
  }

  Widget _fullBleedImage({
    required String asset,
    required double tiltX,
    required double tiltY,
    required Offset drift,
  }) {
    return ClipRect(
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0012)
          ..rotateX(tiltX)
          ..rotateY(tiltY),
        child: Transform.translate(
          offset: drift,
          child: Transform.scale(
            scale: 1.06,
            child: Image.asset(
              asset,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }

  Rect _coinRect(Size size, bool rtl) {
    final diameter = math.min(size.width * 0.42, size.height * 0.66);
    return Rect.fromCenter(
      center: Offset(size.width * (rtl ? 0.17 : 0.62), size.height * 0.5),
      width: diameter,
      height: diameter,
    );
  }

  Widget _panel({
    required Rect panel,
    required double tiltX,
    required double tiltY,
    required Offset drift,
    required bool compact,
  }) {
    Widget image = ClipRect(
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0012)
          ..rotateX(tiltX)
          ..rotateY(tiltY),
        child: Transform.translate(
          offset: drift,
          child: Transform.scale(
            scale: 1.05,
            child: Image.asset(
              _asset,
              fit: BoxFit.contain,
              alignment: Alignment.center,
              filterQuality: FilterQuality.high,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );

    if (!widget.embedded) {
      return Positioned.fromRect(rect: panel, child: image);
    }

    return Positioned.fromRect(
      rect: panel,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(compact ? 22 : 26),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          gradient: const RadialGradient(
            center: Alignment(0, 0.1),
            radius: 0.9,
            colors: [Color(0x332A1809), Color(0xFF0A0A0C)],
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: image,
      ),
    );
  }

  List<Widget> _chips(
    AppLocalizations l10n,
    LandingLayout layout,
    Rect panel,
    double time,
    Size size,
  ) {
    final chips = <(IconData, String, double, double, double)>[
      (Icons.trending_up_rounded, l10n.landingYtd, -0.20, -0.34, 0.0),
      (Icons.show_chart_rounded, l10n.landingAvgCost, 0.30, -0.06, 1.8),
      (Icons.verified_user_outlined, l10n.landingTaxFree, 0.10, 0.34, 3.1),
    ];

    return [
      for (final (icon, label, dx, dy, phase) in chips)
        Positioned(
          left: (panel.center.dx + panel.width * dx)
              .clamp(layout.gutter.toDouble(), size.width - 150)
              .toDouble(),
          top:
              panel.center.dy +
              panel.height * dy +
              math.sin(time * math.pi * 2 + phase) * 5,
          child: Transform.rotate(
            angle: -0.012,
            child: _FloatingChip(icon: icon, label: label, opacity: 0.94),
          ),
        ),
    ];
  }
}

class _FloatingChip extends StatelessWidget {
  const _FloatingChip({
    required this.icon,
    required this.label,
    required this.opacity,
  });

  final IconData icon;
  final String label;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity.clamp(0.4, 1.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xF21A1A1D), Color(0xD9101013)],
          ),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
            BoxShadow(
              color: LandingPalette.accent.withValues(alpha: 0.12),
              blurRadius: 22,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: LandingPalette.accent),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppThemes.fontFamily,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.1,
                  color: LandingPalette.text.withValues(alpha: 0.94),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StagePainter extends CustomPainter {
  _StagePainter({
    required this.time,
    required this.pointer,
    required this.glowCenter,
    required this.glowRadius,
    required this.dust,
    required this.reduceMotion,
    required this.rtl,
  });

  final double time;
  final Offset pointer;
  final Offset glowCenter;
  final double glowRadius;
  final List<_Dust> dust;
  final bool reduceMotion;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0D0D10), Color(0xFF08080A), Color(0xFF050506)],
          stops: [0, 0.55, 1],
        ).createShader(rect),
    );

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            LandingPalette.accent.withValues(alpha: 0.20),
            LandingPalette.accent.withValues(alpha: 0.05),
            LandingPalette.accent.withValues(alpha: 0),
          ],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius)),
    );

    _paintGrid(canvas, size);
    _paintDust(canvas, size);
  }

  void _paintGrid(Canvas canvas, Size size) {
    final horizon = size.height * 0.68;
    final vx = size.width * (rtl ? 0.38 : 0.62) + pointer.dx * 5;
    for (var index = -9; index <= 9; index++) {
      final x = size.width * 0.5 + index * size.width * 0.14;
      canvas.drawLine(
        Offset(vx, horizon),
        Offset(x, size.height + 2),
        Paint()
          ..strokeWidth = 1
          ..color = LandingPalette.accent.withValues(alpha: 0.045),
      );
    }

    final phase = reduceMotion ? 0.0 : (time * 0.85) % 1;
    for (var index = 0; index < 8; index++) {
      final t = ((index / 8) + phase) % 1;
      final y = horizon + (size.height - horizon) * math.pow(t, 2.2).toDouble();
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..strokeWidth = 1
          ..color = LandingPalette.accent.withValues(alpha: 0.08 * (1 - t)),
      );
    }
  }

  void _paintDust(Canvas canvas, Size size) {
    for (final mote in dust) {
      final t = reduceMotion ? 0.0 : time;
      final y = ((mote.y + t * mote.speed) % 1) * size.height;
      final x =
          mote.x * size.width + math.sin(t * 2 * math.pi + mote.phase) * 8;
      final twinkle = reduceMotion
          ? 0.5
          : 0.35 + 0.65 * (0.5 + 0.5 * math.sin(t * 4 * math.pi + mote.phase));
      canvas.drawCircle(
        Offset(x, y),
        mote.radius,
        Paint()
          ..color = (mote.warm ? LandingPalette.accent : Colors.white)
              .withValues(alpha: 0.24 * twinkle),
      );
    }
  }

  @override
  bool shouldRepaint(_StagePainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.pointer != pointer ||
      oldDelegate.glowCenter != glowCenter ||
      oldDelegate.rtl != rtl;
}

class _PanelPainter extends CustomPainter {
  _PanelPainter({
    required this.time,
    required this.dust,
    required this.reduceMotion,
    required this.compact,
    required this.embedded,
  });

  final double time;
  final List<_Dust> dust;
  final bool reduceMotion;
  final bool compact;
  final bool embedded;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = Offset(size.width * 0.44, size.height * 0.5);
    final t = reduceMotion ? 0.12 : time;
    final phase = t * math.pi * 2;

    // Orbit rings and their light dots.
    for (final orbit in const [
      (0.62, 0.22, -0.26, 0.0),
      (0.72, 0.28, 0.34, 2.1),
    ]) {
      final (rx, ry, tilt, offset) = orbit;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(tilt + math.sin(phase + offset) * 0.03);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: size.width * rx * 2,
          height: size.height * ry * 2,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = LandingPalette.accent.withValues(alpha: 0.27),
      );
      final angle = phase + offset;
      final dot = Offset(
        math.cos(angle) * size.width * rx,
        math.sin(angle) * size.height * ry,
      );
      canvas.drawCircle(
        dot,
        5,
        Paint()
          ..color = LandingPalette.accent
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
      canvas.drawCircle(dot, 2.4, Paint()..color = Colors.white);
      canvas.restore();
    }

    // A moving specular sweep across the glass.
    final sweep = (math.sin(phase) + 1) / 2;
    final band = Rect.fromCenter(
      center: Offset(size.width * (sweep - 0.5) * 0.42, 0),
      width: size.width * 0.26,
      height: size.height * 1.8,
    );
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.34);
    canvas.drawRect(
      band,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0x00FFFFFF), Color(0x10FFFFFF), Color(0x00FFFFFF)],
        ).createShader(band),
    );
    canvas.restore();

    // A few dust motes continue over the glass.
    final density = embedded ? 10 : 16;
    for (var index = 0; index < density; index++) {
      final mote = dust[index % dust.length];
      final y = ((mote.y + t * mote.speed * 0.7) % 1) * size.height;
      final x = mote.x * size.width;
      canvas.drawCircle(
        Offset(x, y),
        mote.radius * 0.9,
        Paint()..color = Colors.white.withValues(alpha: 0.14),
      );
    }

    // A quiet vignette so the panel edge and chips stay legible.
    if (compact || embedded) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = const RadialGradient(
            radius: 1.05,
            colors: [Color(0x00000000), Color(0x55000000)],
            stops: [0.55, 1],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(_PanelPainter oldDelegate) =>
      oldDelegate.time != time || oldDelegate.embedded != embedded;
}

class _Dust {
  const _Dust({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.phase,
    required this.warm,
  });

  final double x;
  final double y;
  final double radius;
  final double speed;
  final double phase;
  final bool warm;
}
