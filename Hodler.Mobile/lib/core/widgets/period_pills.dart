import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';

/// The pill row that picks the window a chart draws.
///
/// One control for every chart in the app, so the portfolio's yearly chart and
/// the insights price chart read as the same instrument: a recessed track with
/// one accent-filled pill, sized to its labels rather than stretched across the
/// card. The row itself does not scroll or centre; callers decide how the
/// control sits in the space they have, usually through [ScrollablePeriodPills].
class PeriodPills extends StatelessWidget {
  /// Pill labels in display order, e.g. `1W`, `1M`, `1Y`. Abbreviations are
  /// used on purpose: they are the same in every shipped language, so the
  /// control never reflows between locales.
  final List<String> labels;

  /// Index into [labels] of the active window.
  final int selectedIndex;

  final ValueChanged<int> onSelected;

  /// Optional keys for the pills, one per label. A caller that has to bring a
  /// pill into view (see [ScrollablePeriodPills]) needs a handle on the built
  /// row; a plain caller leaves this null.
  final List<Key>? itemKeys;

  const PeriodPills({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.itemKeys,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        // Dark keeps the recessed well the glass card already provides. On the
        // white light card a `surface` track would vanish, so the recess is the
        // same faint ink tint the light theme gives its input fields.
        color: context.theme.brightness == Brightness.dark
            ? cs.surface
            : cs.onSurface.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < labels.length; index++)
            Semantics(
              button: true,
              selected: index == selectedIndex,
              label: labels[index],
              excludeSemantics: true,
              child: GestureDetector(
                key: itemKeys != null && index < itemKeys!.length
                    ? itemKeys![index]
                    : null,
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(index),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 40),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: index == selectedIndex
                        ? AppThemes.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    labels[index],
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: index == selectedIndex
                          ? AppThemes.onAccent
                          : cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A [PeriodPills] row that fits the space its card gives it.
///
/// While the labels fit, the track is centred exactly as [PeriodPills] draws
/// it. When a phone cannot hold every window — the price chart's eight — the
/// row scrolls sideways instead of overflowing, and the active pill is brought
/// fully into view so the window the chart is drawing is never the one hidden
/// past the edge. The track keeps rendering to its labels; it is never
/// stretched to the card's width.
class ScrollablePeriodPills extends StatefulWidget {
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// The width the row may occupy.
  ///
  /// A card that has already measured its content passes it, because a
  /// [LayoutBuilder] inside an [IntrinsicHeight] row cannot answer intrinsic
  /// queries. Everywhere else the row measures itself.
  final double? maxWidth;

  const ScrollablePeriodPills({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.maxWidth,
  });

  @override
  State<ScrollablePeriodPills> createState() => _ScrollablePeriodPillsState();
}

class _ScrollablePeriodPillsState extends State<ScrollablePeriodPills> {
  final ScrollController _controller = ScrollController();
  late List<GlobalKey> _pillKeys;

  /// The row's scroll geometry, so the row can fade the edge that hides a pill
  /// and only that edge.
  bool _scrollable = false;
  bool _atStart = true;
  bool _atEnd = true;

  /// How much of the row dissolves into the card where it continues.
  static const double _fadeSize = 20;

  static List<GlobalKey> _keysFor(int length) =>
      List.generate(length, (_) => GlobalKey(debugLabel: 'period-pill'));

  @override
  void initState() {
    super.initState();
    _pillKeys = _keysFor(widget.labels.length);
    _controller.addListener(_syncEdges);
    _scheduleReveal();
  }

  @override
  void didUpdateWidget(covariant ScrollablePeriodPills oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.labels.length != widget.labels.length) {
      _pillKeys = _keysFor(widget.labels.length);
    }
    if (oldWidget.selectedIndex != widget.selectedIndex ||
        oldWidget.maxWidth != widget.maxWidth) {
      _scheduleReveal();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_syncEdges);
    _controller.dispose();
    super.dispose();
  }

  void _scheduleReveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _revealSelected();
      _syncEdges();
    });
  }

  /// Remembers which edges are clipped so the row can fade exactly those.
  void _syncEdges() {
    if (!mounted || !_controller.hasClients) return;
    final position = _controller.position;
    final scrollable = position.maxScrollExtent > 0.5;
    final atStart = position.pixels <= 0.5;
    final atEnd = position.pixels >= position.maxScrollExtent - 0.5;
    if (scrollable == _scrollable && atStart == _atStart && atEnd == _atEnd) {
      return;
    }
    setState(() {
      _scrollable = scrollable;
      _atStart = atStart;
      _atEnd = atEnd;
    });
  }

  /// Scrolls only when the active pill is clipped, so tapping a visible pill
  /// never nudges the row and the first layout does not jump.
  void _revealSelected() {
    final index = widget.selectedIndex;
    if (index < 0 || index >= _pillKeys.length || !_controller.hasClients) {
      return;
    }

    final item = _pillKeys[index].currentContext?.findRenderObject();
    if (item is! RenderBox || !item.hasSize) return;

    final position = _controller.position;
    final viewport = RenderAbstractViewport.of(item);
    final leading = viewport.getOffsetToReveal(item, 0).offset;
    final trailing = viewport.getOffsetToReveal(item, 1).offset;
    final first = math.min(leading, trailing);
    final last = math.max(leading, trailing);
    if (position.pixels >= first - 0.5 && position.pixels <= last + 0.5) {
      return;
    }

    final target = viewport
        .getOffsetToReveal(item, 0.5)
        .offset
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    position.jumpTo(target);
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = widget.maxWidth;
    if (maxWidth != null) return _row(context, maxWidth);

    return LayoutBuilder(
      builder: (context, constraints) => _row(context, constraints.maxWidth),
    );
  }

  Widget _row(BuildContext context, double width) {
    if (width <= 0) return const SizedBox.shrink();

    final row = SizedBox(
      width: width,
      child: SingleChildScrollView(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: width),
          child: Center(
            child: PeriodPills(
              labels: widget.labels,
              selectedIndex: widget.selectedIndex,
              itemKeys: _pillKeys,
              onSelected: widget.onSelected,
            ),
          ),
        ),
      ),
    );

    // "Start" is the reading-direction start, so the fades mirror with the row
    // in Arabic and Farsi while the gradient itself stays physical.
    final rightToLeft = Directionality.of(context) == TextDirection.rtl;
    final fadeLeading = _scrollable && !_atStart;
    final fadeTrailing = _scrollable && !_atEnd;
    final fadeLeft = rightToLeft ? fadeTrailing : fadeLeading;
    final fadeRight = rightToLeft ? fadeLeading : fadeTrailing;
    if (!fadeLeft && !fadeRight) return row;

    final stop = math.min(_fadeSize / width, 0.5);
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => LinearGradient(
        colors: [
          if (fadeLeft) Colors.transparent else Colors.black,
          if (fadeLeft) Colors.black,
          if (fadeRight) Colors.black,
          if (fadeRight) Colors.transparent else Colors.black,
        ],
        stops: [0, if (fadeLeft) stop, if (fadeRight) 1 - stop, 1],
      ).createShader(bounds),
      child: row,
    );
  }
}
