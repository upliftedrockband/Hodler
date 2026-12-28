import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:hodler/core/constants/app_links.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/models/supported_locale.dart';
import 'package:hodler/core/utils/link_launcher.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/donate_bitcoin_dialog.dart';
import 'package:hodler/core/widgets/flag_icon.dart';
import 'package:hodler/core/widgets/hodler_logo.dart';
import 'package:hodler/core/widgets/support_service_button.dart';
import 'package:hodler/features/exchange/domain/exchange_data.dart';
import 'package:hodler/features/landing/presentation/impressum_page.dart';
import 'package:hodler/features/landing/presentation/privacy_policy_page.dart';
import 'package:hodler/features/landing/presentation/terms_of_use_page.dart';
import 'package:hodler/features/landing/presentation/landing_devices.dart';
import 'package:hodler/features/landing/presentation/landing_previews.dart';
import 'package:hodler/features/landing/presentation/landing_reveal.dart';
import 'package:hodler/features/landing/presentation/landing_style.dart';
import 'package:hodler/features/landing/presentation/landing_tilt.dart';
import 'package:hodler/l10n/app_localizations.dart';

class IntegrationsSection extends StatefulWidget {
  const IntegrationsSection({super.key, required this.onShowConnections});

  /// Scrolls to the FAQ answer that explains what a connection actually is.
  final VoidCallback onShowConnections;

  @override
  State<IntegrationsSection> createState() => _IntegrationsSectionState();
}

class _IntegrationsSectionState extends State<IntegrationsSection>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _gap = 12.0;
  static const _edgeFade = 36.0;

  /// The rail drifts at a calm reading pace rather than snapping between
  /// cards. The lap is long because it carries every connect option, not just
  /// the ones with bundled artwork.
  static const _driftSpeed = 30.0;

  /// The public list of what a visitor can connect: every hardware wallet,
  /// manual address entry, and every exchange Hodler can import from. Exchanges
  /// are read from that catalogue instead of repeated here, so a newly
  /// supported exchange appears on the page without a second edit.
  static final _items = <_IntegrationItem>[
    const _IntegrationItem(
      'BitBox02',
      asset: 'assets/images/wallets/bitbox.png',
    ),
    const _IntegrationItem(
      'Coldcard',
      asset: 'assets/images/wallets/coldcard.png',
    ),
    const _IntegrationItem('Ledger', asset: 'assets/images/wallets/ledger.png'),
    const _IntegrationItem('Trezor', asset: 'assets/images/wallets/trezor.png'),
    const _IntegrationItem(
      'Keystone',
      asset: 'assets/images/wallets/keystone.png',
    ),
    const _IntegrationItem('Liana', asset: 'assets/images/wallets/liana.png'),
    const _IntegrationItem.manual(),
    for (final exchange in ExchangeData.selectable)
      _IntegrationItem(
        exchange.name,
        asset: exchange.logoPath.isEmpty ? null : exchange.logoPath,
      ),
  ];

  final _controller = ScrollController();

  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;

  ScrollPosition? _pagePosition;
  double _tileWidth = 170;
  bool _visible = false;
  bool _hovered = false;
  bool _dragging = false;
  bool _appActive = true;
  bool _motionAllowed = true;
  bool _canGoBack = false;
  bool _canGoForward = true;

  /// Width of one full lap of the rail, including the gap that separates the
  /// last tile of a lap from the first tile of the next one. The loop is
  /// seamless because the track repeats on exactly this period.
  double get _pitch => _items.length * (_tileWidth + _gap);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_tick);
    _controller.addListener(_updateArrows);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motionAllowed = !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);
    _tileWidth = LandingLayout.of(context).compact ? 150.0 : 170.0;

    // The landing page is one long vertical scroll. Watch it so the loop only
    // runs while the rail is actually on screen.
    final pagePosition = Scrollable.maybeOf(
      context,
      axis: Axis.vertical,
    )?.position;
    if (!identical(pagePosition, _pagePosition)) {
      _pagePosition?.removeListener(_checkVisibility);
      _pagePosition = pagePosition;
      _pagePosition?.addListener(_checkVisibility);
    }

    _syncTicker();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _checkVisibility();
      _updateArrows();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final appActive = state == AppLifecycleState.resumed;
    if (appActive == _appActive) return;
    _appActive = appActive;
    _syncTicker();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pagePosition?.removeListener(_checkVisibility);
    _ticker
      ..stop()
      ..dispose();
    _controller
      ..removeListener(_updateArrows)
      ..dispose();
    super.dispose();
  }

  void _tick(Duration elapsed) {
    final delta = elapsed - _lastTick;
    _lastTick = elapsed;
    if (delta <= Duration.zero || !_controller.hasClients) return;

    final position = _controller.position;
    if (!position.hasContentDimensions) return;

    final seconds = delta.inMicroseconds / Duration.microsecondsPerSecond;
    final step = _driftSpeed * seconds.clamp(0.0, 0.1).toDouble();
    // A manual scrub can park the rail anywhere in the repeated track; reducing
    // modulo one lap keeps the drift going without a visible jump.
    position.jumpTo((position.pixels + step) % _pitch);
  }

  /// Starts or stops the drift so it only runs when it can be seen, is not
  /// being read or dragged, and the app is in the foreground. The rail has no
  /// pause control: it settles under the pointer and runs on its own again as
  /// soon as the pointer leaves.
  void _syncTicker() {
    if (!mounted) return;
    final shouldRun =
        _motionAllowed && _visible && _appActive && !_hovered && !_dragging;
    if (shouldRun) {
      if (!_ticker.isActive) {
        _lastTick = Duration.zero;
        _ticker.start();
      }
    } else if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  void _checkVisibility() {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final viewportState = Scrollable.maybeOf(context, axis: Axis.vertical);
    final viewport = viewportState?.context.findRenderObject() as RenderBox?;
    bool visible;
    if (viewport == null || !viewport.hasSize) {
      visible = true;
    } else {
      final top = box.localToGlobal(Offset.zero).dy;
      final viewportTop = viewport.localToGlobal(Offset.zero).dy;
      final viewportBottom = viewportTop + viewport.size.height;
      visible = top + box.size.height > viewportTop && top < viewportBottom;
    }
    if (visible == _visible) return;
    _visible = visible;
    _syncTicker();
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (!_motionAllowed) return false;
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      if (!_dragging) {
        _dragging = true;
        _syncTicker();
      }
    } else if (notification is ScrollEndNotification && _dragging) {
      _dragging = false;
      _syncTicker();
    }
    return false;
  }

  void _setHovered(bool hovered) {
    if (_hovered == hovered) return;
    _hovered = hovered;
    _syncTicker();
  }

  void _updateArrows() {
    if (!mounted || _motionAllowed || !_controller.hasClients) return;
    final position = _controller.position;
    final canGoBack = position.pixels > 1;
    final canGoForward = position.pixels < position.maxScrollExtent - 1;
    if (canGoBack == _canGoBack && canGoForward == _canGoForward) return;
    setState(() {
      _canGoBack = canGoBack;
      _canGoForward = canGoForward;
    });
  }

  void _scroll(int direction) {
    if (!_controller.hasClients) return;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final position = _controller.position;
    final target = (position.pixels + direction * (_tileWidth + _gap) * 2)
        .clamp(0.0, position.maxScrollExtent);
    _controller.animateTo(
      target.toDouble(),
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  /// Motion mode runs without a control: the rail drifts on its own and stops
  /// under the pointer. With reduce motion on there is no drift and the track
  /// renders once, so the paged chevrons are the only way to reach the rest of
  /// the list.
  Widget? _buildControls(AppLocalizations l10n) {
    if (_motionAllowed) return null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LandingIconButton(
          icon: Icons.chevron_left,
          tooltip: l10n.landingIntegrationsPrev,
          onPressed: _canGoBack ? () => _scroll(-1) : null,
        ),
        const SizedBox(width: 8),
        LandingIconButton(
          icon: Icons.chevron_right,
          tooltip: l10n.landingIntegrationsNext,
          onPressed: _canGoForward ? () => _scroll(1) : null,
        ),
      ],
    );
  }

  Widget _buildTrack(double tileWidth, int copies) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var copy = 0; copy < copies; copy++)
          // Only the first lap is read out; the repeats exist to make the wrap
          // invisible, not to duplicate the list for screen readers.
          ExcludeSemantics(
            excluding: copy > 0,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < _items.length; i++) ...[
                  if (i > 0) const SizedBox(width: _gap),
                  if (_items[i].isManual)
                    _ManualEntryTile(width: tileWidth)
                  else
                    _IntegrationTile(item: _items[i], width: tileWidth),
                ],
                // Closes the lap: the gap after the last tile is what makes the
                // repeated track line up on exactly [_pitch].
                const SizedBox(width: _gap),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final layout = LandingLayout.of(context);
    final tileWidth = _tileWidth;
    final controls = _buildControls(l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.landingIntegrationsTitle,
                      style: LandingText.h2(context),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Text(
                      l10n.landingIntegrationsBody,
                      style: LandingText.body(context),
                    ),
                  ),
                ],
              ),
            ),
            if (!layout.compact && controls != null) ...[
              const SizedBox(width: 24),
              controls,
            ],
          ],
        ),
        const SizedBox(height: 28),
        LayoutBuilder(
          builder: (context, constraints) {
            final copies = !_motionAllowed
                ? 1
                : math.max(
                    2,
                    constraints.hasBoundedWidth
                        ? (constraints.maxWidth / _pitch).ceil() + 1
                        : 3,
                  );
            final rail = ScrollConfiguration(
              behavior: const _LandingScrollBehavior(),
              child: NotificationListener<ScrollNotification>(
                onNotification: _handleScrollNotification,
                child: MouseRegion(
                  onEnter: (_) => _setHovered(true),
                  onExit: (_) => _setHovered(false),
                  child: SingleChildScrollView(
                    controller: _controller,
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(bottom: 2),
                    child: _buildTrack(tileWidth, copies),
                  ),
                ),
              ),
            );
            if (!_motionAllowed) return rail;
            return ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) {
                final fade = (_edgeFade / bounds.width).clamp(0.0, 0.12);
                return LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: const [
                    Colors.transparent,
                    Colors.white,
                    Colors.white,
                    Colors.transparent,
                  ],
                  stops: [0.0, fade, 1 - fade, 1.0],
                ).createShader(bounds);
              },
              child: rail,
            );
          },
        ),
        if (layout.compact && controls != null) ...[
          const SizedBox(height: 16),
          controls,
        ],
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: LandingTextLink(
            label: l10n.landingHowConnectionsWork,
            icon: Icons.arrow_downward,
            onPressed: widget.onShowConnections,
          ),
        ),
      ],
    );
  }
}

class _IntegrationItem {
  const _IntegrationItem(this.name, {required this.asset}) : isManual = false;

  const _IntegrationItem.manual() : name = '', asset = null, isManual = true;

  final String name;

  /// Bundled brand mark. Null falls back to the exchange's initials on the
  /// same white plate, so an exchange without artwork still has a tile.
  final String? asset;

  final bool isManual;
}

class _IntegrationTile extends StatelessWidget {
  const _IntegrationTile({required this.item, required this.width});

  final _IntegrationItem item;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 108,
      padding: const EdgeInsets.all(14),
      decoration: LandingDecor.panel(radius: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
            ),
            child: item.asset == null
                ? _ExchangeInitials(name: item.name)
                : Image.asset(
                    item.asset!,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium,
                    excludeFromSemantics: true,
                  ),
          ),
          const SizedBox(height: 10),
          Text(
            item.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppThemes.fontFamily,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: LandingPalette.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// Stands in for an exchange without a bundled brand mark: the first two
/// letters of its name on the same white plate a real mark uses. The accent
/// ink is the contrast-safe orange for white surfaces, not the fill colour.
class _ExchangeInitials extends StatelessWidget {
  const _ExchangeInitials({required this.name});

  final String name;

  String get _initials {
    final letters = name.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    if (letters.isEmpty) return '?';
    return letters.length <= 2 ? letters : letters.substring(0, 2);
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Center(
        child: Text(
          _initials,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: AppThemes.fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            color: AppThemes.primaryOnLight,
          ),
        ),
      ),
    );
  }
}

class _ManualEntryTile extends StatelessWidget {
  const _ManualEntryTile({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: width,
      height: 108,
      padding: const EdgeInsets.all(14),
      decoration: LandingDecor.panel(radius: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: LandingPalette.accent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.currency_bitcoin,
              size: 24,
              color: LandingPalette.accentInk,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.landingAnyAddress,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppThemes.fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: LandingPalette.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _LandingScrollBehavior extends MaterialScrollBehavior {
  const _LandingScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}

class FeaturesSection extends StatelessWidget {
  const FeaturesSection({
    super.key,
    required this.hidden,
    required this.onToggleHidden,
    this.controller,
  });

  final bool hidden;
  final VoidCallback onToggleHidden;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final layout = LandingLayout.of(context);

    // The chapters carry their own headings, so the section opens on the
    // title alone: a body paragraph here only restated the chapters in
    // implementation language nobody outside the codebase needs.
    final intro = Semantics(
      header: true,
      child: Text(l10n.landingFeaturesTitle, style: LandingText.h2(context)),
    );

    Widget reveal(Widget child) => controller == null
        ? child
        : LandingReveal(controller: controller!, child: child);

    final chapters = <Widget>[
      reveal(
        _Chapter(
          copy: _FeatureCopy(
            title: l10n.landingFeature1Title,
            body: l10n.landingFeature1Body,
            points: [
              l10n.landingFeature1Point1,
              l10n.landingFeature1Point2,
              l10n.landingFeature1Point3,
            ],
          ),
          visual: PortfolioSnapshotCard(hidden: hidden),
        ),
      ),
      reveal(
        _Chapter(
          reverse: true,
          copy: _FeatureCopy(
            title: l10n.landingFeature2Title,
            body: l10n.landingFeature2Body,
            points: [
              l10n.landingFeature2Point1,
              l10n.landingFeature2Point2,
              l10n.landingFeature2Point3,
            ],
          ),
          visual: LedgerPreviewCard(hidden: hidden),
        ),
      ),
      reveal(
        _Chapter(
          copy: _FeatureCopy(
            title: l10n.landingFeature3Title,
            body: l10n.landingFeature3Body,
            points: [
              l10n.landingFeature3Point1,
              l10n.landingFeature3Point2,
              l10n.landingFeature3Point3,
            ],
          ),
          visual: TaxPreviewCard(
            hidden: hidden,
            onToggleHidden: onToggleHidden,
          ),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        intro,
        for (var i = 0; i < chapters.length; i++) ...[
          SizedBox(
            height: i == 0 ? layout.sectionGap : layout.sectionGap * 0.8,
          ),
          chapters[i],
        ],
        SizedBox(height: layout.sectionGap * 0.8),
        reveal(EverywhereSection(hidden: hidden)),
        const SizedBox(height: 18),
        Text(
          l10n.landingIllustrative,
          style: LandingText.small.copyWith(fontSize: 11.5),
        ),
      ],
    );
  }
}

class _Chapter extends StatelessWidget {
  const _Chapter({
    required this.copy,
    required this.visual,
    this.reverse = false,
  });

  final Widget copy;
  final Widget visual;
  final bool reverse;

  @override
  Widget build(BuildContext context) {
    final layout = LandingLayout.of(context);
    final tiltedVisual = layout.wide ? LandingTilt(child: visual) : visual;
    if (!layout.wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [copy, const SizedBox(height: 28), visual],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (!reverse) ...[
          Expanded(flex: 5, child: copy),
          const SizedBox(width: 64),
          Expanded(flex: 6, child: tiltedVisual),
        ] else ...[
          Expanded(flex: 6, child: tiltedVisual),
          const SizedBox(width: 64),
          Expanded(flex: 5, child: copy),
        ],
      ],
    );
  }
}

class _FeatureCopy extends StatelessWidget {
  const _FeatureCopy({
    required this.title,
    required this.body,
    required this.points,
  });

  final String title;
  final String body;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: LandingText.h3(context)),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(body, style: LandingText.body(context)),
        ),
        const SizedBox(height: 24),
        for (final point in points)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 3),
                  child: Icon(
                    Icons.check_rounded,
                    size: 17,
                    color: LandingPalette.accent,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    point,
                    style: TextStyle(
                      fontFamily: AppThemes.fontFamily,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                      color: LandingPalette.text.withValues(alpha: 0.86),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A quiet inline link to a legal document, aligned to the copy column's
/// edge. Underlined at rest so it reads as a link, not a third button, and
/// raised to the foreground on hover and focus.
class _LegalTextLink extends StatelessWidget {
  const _LegalTextLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.focused)
              ? LandingPalette.text
              : LandingPalette.text.withValues(alpha: 0.82),
        ),
        overlayColor: WidgetStatePropertyAll(
          Colors.white.withValues(alpha: 0.05),
        ),
        minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(
            fontFamily: AppThemes.fontFamily,
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            height: 1.35,
            decoration: TextDecoration.underline,
            decorationColor: LandingPalette.hairlineStrong,
            decorationThickness: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(label)),
          const SizedBox(width: 7),
          const Icon(
            Icons.arrow_forward,
            size: 15,
            color: LandingPalette.accent,
          ),
        ],
      ),
    );
  }
}

class PrivacySection extends StatelessWidget {
  const PrivacySection({super.key, required this.onOpenApp});

  /// Null on the static site, which has no app to open: the source link then
  /// stands alone.
  final VoidCallback? onOpenApp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final layout = LandingLayout.of(context);

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.landingPrivacyTitle, style: LandingText.h2(context)),
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Text(
            l10n.landingPrivacyBody,
            style: LandingText.lead(context),
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            if (onOpenApp != null)
              LandingButton(
                label: l10n.landingOpenApp,
                icon: Icons.arrow_forward,
                onPressed: onOpenApp,
              ),
            LandingButton(
              label: l10n.landingReadSource,
              icon: Icons.arrow_outward,
              variant: LandingButtonVariant.secondary,
              onPressed: () =>
                  openExternalLink(context, AppLinks.githubRepository),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: _LegalTextLink(
            label: l10n.landingPrivacyPolicyLink,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const LandingPrivacyPolicyPage(),
              ),
            ),
          ),
        ),
      ],
    );

    final points = Column(
      children: [
        _PrivacyPoint(
          icon: Icons.visibility_off_outlined,
          title: l10n.landingPrivacyPoint1Title,
          body: l10n.landingPrivacyPoint1Body,
        ),
        const LandingRule(),
        _PrivacyPoint(
          icon: Icons.dns_outlined,
          title: l10n.landingPrivacyPoint2Title,
          body: l10n.landingPrivacyPoint2Body,
        ),
        const LandingRule(),
        _PrivacyPoint(
          icon: Icons.lock_outline,
          title: l10n.landingPrivacyPoint3Title,
          body: l10n.landingPrivacyPoint3Body,
        ),
      ],
    );

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        // Kept fully inside the Stack so the wash fades to nothing before the
        // clipped edges; a bleeding glow leaves a visible rectangular seam.
        PositionedDirectional(
          top: 0,
          end: 0,
          child: IgnorePointer(
            child: SizedBox(
              width: math.min(320.0, layout.width - layout.gutter * 2),
              height: math.min(320.0, layout.width - layout.gutter * 2),
              child: DecoratedBox(decoration: LandingDecor.glow(alpha: 0.12)),
            ),
          ),
        ),
        layout.wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: copy),
                  const SizedBox(width: 80),
                  Expanded(flex: 6, child: points),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [copy, const SizedBox(height: 40), points],
              ),
      ],
    );
  }
}

class _PrivacyPoint extends StatelessWidget {
  const _PrivacyPoint({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: LandingPalette.hairlineStrong),
            ),
            child: Icon(icon, size: 19, color: LandingPalette.accent),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: AppThemes.fontFamily,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: LandingPalette.text,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: LandingText.body(context).copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LanguagesSection extends StatelessWidget {
  const LanguagesSection({super.key, required this.onLocaleSelected});

  final ValueChanged<String> onLocaleSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final layout = LandingLayout.of(context);
    final currentLocale = Localizations.localeOf(context).languageCode;

    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.landingLanguagesTitle,
            style: LandingText.h2(context),
          ),
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Text(
            l10n.landingLanguagesBody,
            style: LandingText.lead(context),
          ),
        ),
        const SizedBox(height: 16),
        Text(l10n.landingLanguageNote, style: LandingText.small),
      ],
    );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.landingCurrencies.toUpperCase(),
          style: LandingText.label.copyWith(
            color: LandingPalette.text.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final currency in FiatCurrency.values)
              if (currency != FiatCurrency.none)
                _CurrencyChip(currency: currency),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          l10n.landingLanguages.toUpperCase(),
          style: LandingText.label.copyWith(
            color: LandingPalette.text.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final locale in SupportedLocale.values)
              _LanguageChip(
                locale: locale,
                selected: locale.code == currentLocale,
                onPressed: () => onLocaleSelected(locale.code),
              ),
          ],
        ),
      ],
    );

    return layout.wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: intro),
              const SizedBox(width: 80),
              Expanded(flex: 6, child: content),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [intro, const SizedBox(height: 40), content],
          );
  }
}

class _CurrencyChip extends StatelessWidget {
  const _CurrencyChip({required this.currency});

  final FiatCurrency currency;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: LandingPalette.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FlagIcon(countryCode: currency.flag, size: 18),
          const SizedBox(width: 9),
          Text(
            currency.code,
            style: LandingText.mono(12, color: LandingPalette.text),
          ),
        ],
      ),
    );
  }
}

class _LanguageChip extends StatelessWidget {
  const _LanguageChip({
    required this.locale,
    required this.selected,
    required this.onPressed,
  });

  final SupportedLocale locale;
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
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              border: Border.all(
                color: selected
                    ? LandingPalette.accent
                    : LandingPalette.hairline,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FlagIcon(countryCode: locale.flag, size: 18),
                const SizedBox(width: 8),
                Text(
                  locale.nativeName,
                  style: TextStyle(
                    fontFamily: AppThemes.fontFamily,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                    color: selected
                        ? LandingPalette.accentInk
                        : LandingPalette.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FaqSection extends StatefulWidget {
  const FaqSection({super.key});

  /// The connection explainer leads the list, so "How connections work" in the
  /// integrations band can jump straight into a readable answer.
  static const connectionsIndex = 0;

  @override
  State<FaqSection> createState() => FaqSectionState();
}

class FaqSectionState extends State<FaqSection> {
  /// Open items live here rather than inside each row, so a link elsewhere on
  /// the page can expand the answer it points at.
  final Set<int> _open = {1};

  /// Expands [index] without closing anything already open.
  void open(int index) {
    if (_open.contains(index)) return;
    setState(() => _open.add(index));
  }

  void _toggle(int index) {
    setState(() {
      if (!_open.remove(index)) _open.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final layout = LandingLayout.of(context);
    final items = [
      (l10n.landingFaqConnectionsQ, l10n.landingFaqConnectionsA),
      (l10n.landingFaq1Q, l10n.landingFaq1A),
      (l10n.landingFaq2Q, l10n.landingFaq2A),
      (l10n.landingFaq3Q, l10n.landingFaq3A),
      (l10n.landingFaq4Q, l10n.landingFaq4A),
      (l10n.landingFaq5Q, l10n.landingFaq5A),
    ];

    final heading = Semantics(
      header: true,
      child: Text(l10n.landingFaqTitle, style: LandingText.h2(context)),
    );

    final list = Column(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const LandingRule(),
          _FaqItem(
            question: items[i].$1,
            answer: items[i].$2,
            open: _open.contains(i),
            onToggle: () => _toggle(i),
          ),
        ],
      ],
    );

    return layout.wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: heading,
                ),
              ),
              const SizedBox(width: 72),
              Expanded(flex: 7, child: list),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [heading, const SizedBox(height: 24), list],
          );
  }
}

class _FaqItem extends StatelessWidget {
  const _FaqItem({
    required this.question,
    required this.answer,
    required this.open,
    required this.onToggle,
  });

  final String question;
  final String answer;
  final bool open;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return InkWell(
      onTap: onToggle,
      // The header carries the button semantics (question only); the answer
      // below stays readable as body text instead of becoming part of the
      // button's accessible name.
      excludeFromSemantics: true,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              container: true,
              button: true,
              expanded: open,
              onTap: onToggle,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      question,
                      style: const TextStyle(
                        fontFamily: AppThemes.fontFamily,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                        color: LandingPalette.text,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: AnimatedSwitcher(
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 180),
                      child: Icon(
                        open ? Icons.remove : Icons.add,
                        key: ValueKey(open),
                        size: 18,
                        color: LandingPalette.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (open)
              Semantics(
                container: true,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(top: 10, end: 32),
                  // Keeps the long connection answer inside a readable measure
                  // instead of stretching across the whole FAQ column.
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Text(
                      answer,
                      style: LandingText.body(context).copyWith(fontSize: 14),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class GithubSection extends StatelessWidget {
  const GithubSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final layout = LandingLayout.of(context);

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.landingGithubTitle, style: LandingText.h2(context)),
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(l10n.landingGithubBody, style: LandingText.lead(context)),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            LandingButton(
              label: l10n.landingStarGithub,
              icon: Icons.star_outline,
              variant: LandingButtonVariant.secondary,
              onPressed: () =>
                  openExternalLink(context, AppLinks.githubRepository),
            ),
            LandingButton(
              label: l10n.landingReportIssue,
              icon: Icons.bug_report_outlined,
              variant: LandingButtonVariant.ghost,
              onPressed: () => openExternalLink(context, AppLinks.githubIssues),
            ),
          ],
        ),
      ],
    );

    return layout.wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 5, child: copy),
              const SizedBox(width: 80),
              const Expanded(flex: 6, child: _SupportBlock()),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [copy, const SizedBox(height: 36), const _SupportBlock()],
          );
  }
}

/// Voluntary support, kept inside the source band: the project stays free and
/// nothing is gated, so the ask is a footnote to the open-source story rather
/// than a call to action of its own.
class _SupportBlock extends StatelessWidget {
  const _SupportBlock();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: LandingDecor.panel(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(
                Icons.favorite_border,
                size: 16,
                color: LandingPalette.accent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.landingSupportTitle,
                    style: const TextStyle(
                      fontFamily: AppThemes.fontFamily,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: LandingPalette.text,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // The paragraph takes the panel's whole measure instead of stopping
          // at a 440px column, so the card reads as one block rather than a
          // left-aligned column floating in empty space.
          Text(
            l10n.landingSupportBody,
            style: LandingText.body(
              context,
            ).copyWith(fontSize: 14, height: 1.6),
          ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) => SupportServiceButtons(
              stacked: SupportServiceButtons.stacksAt(constraints.maxWidth),
              coffee: SupportServiceButton.coffee(
                label: l10n.supportCoffeeButton,
                onPressed: () =>
                    openExternalLink(context, AppLinks.buyMeACoffee),
              ),
              kofi: SupportServiceButton.kofi(
                label: l10n.supportKofiButton,
                onPressed: () => openExternalLink(context, AppLinks.koFi),
              ),
              patreon: SupportServiceButton.patreon(
                label: l10n.supportPatreonButton,
                onPressed: () => openExternalLink(context, AppLinks.patreon),
              ),
              bitcoin: SupportServiceButton.bitcoin(
                label: l10n.supportBitcoinButton,
                tooltip: l10n.supportBitcoinTooltip,
                onPressed: () => showDonateBitcoinDialog(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FinalCtaSection extends StatelessWidget {
  const FinalCtaSection({
    super.key,
    required this.action,
    required this.label,
    required this.body,
  });

  /// The page's primary action; its own label is replaced by [label], the
  /// closing section's wording.
  final LandingPrimaryAction action;
  final String label;
  final String body;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Align(
              alignment: const Alignment(0, -0.35),
              child: SizedBox(
                width: 560,
                height: 420,
                child: DecoratedBox(decoration: LandingDecor.glow(alpha: 0.13)),
              ),
            ),
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                const HodlerLogoMark(size: 54),
                const SizedBox(height: 26),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.landingFinalTitle,
                    textAlign: TextAlign.center,
                    style: LandingText.h2(context),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: LandingText.lead(context),
                ),
                const SizedBox(height: 30),
                LandingButton(
                  label: label,
                  icon: action.icon,
                  onPressed: action.onPressed,
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.landingFooterBitcoinOnly,
                  style: LandingText.small.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The page's closing line: the lockup returns to the left edge, and the few
/// destinations a visitor may still want after reading (privacy, legal notice,
/// terms, source) close the row on the right. The tagline, the project/support
/// groups and the legal stamp that used to stack above it repeated the chapters
/// and the source band earlier on the page, so the footer now ends the page
/// instead of summarising it a second time.
class FooterSection extends StatelessWidget {
  const FooterSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final layout = LandingLayout.of(context);

    void openPrivacy() => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LandingPrivacyPolicyPage()),
    );

    void openImpressum() => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const ImpressumPage()));

    void openTerms() => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const LandingTermsPage()));

    // The links plus the lockup still fit on one line on a wide phone, and the
    // wrap in the stacked layout keeps them from becoming a ragged last line
    // when the German label is longer than the English one.
    final stacked = layout.width < 480;

    // The row's ends are the lockup and the last link's glyph. Drop the
    // matching text-button inset on those two edges so both sit exactly on the
    // page's gutters instead of floating a padding width inside them.
    final links = [
      _FooterLink(
        label: l10n.landingFooterPrivacy,
        onPressed: openPrivacy,
        padding: EdgeInsetsDirectional.only(start: stacked ? 0 : 10, end: 10),
      ),
      _FooterLink(
        label: l10n.landingFooterImpressum,
        onPressed: openImpressum,
        padding: const EdgeInsetsDirectional.only(start: 10, end: 10),
      ),
      _FooterLink(
        label: l10n.landingFooterTerms,
        onPressed: openTerms,
        padding: const EdgeInsetsDirectional.only(start: 10, end: 10),
      ),
      _FooterLink(
        label: l10n.landingFooterSource,
        icon: Icons.open_in_new,
        padding: EdgeInsetsDirectional.only(start: 10, end: stacked ? 10 : 0),
        onPressed: () => openExternalLink(context, AppLinks.githubRepository),
      ),
    ];

    const lockup = HodlerLogoLockup(height: 26);

    if (stacked) {
      return SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            lockup,
            const SizedBox(height: 12),
            Wrap(
              spacing: 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: links,
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        lockup,
        const SizedBox(width: 24),
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: links,
          ),
        ),
      ],
    );
  }
}

/// A footer link is a quiet line of text, not a call to action: muted at rest,
/// it resolves to the page's foreground on hover and focus. Its height still
/// clears the 44px touch target.
class _FooterLink extends StatelessWidget {
  const _FooterLink({
    required this.label,
    required this.onPressed,
    required this.padding,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final EdgeInsetsGeometry padding;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final muted = LandingPalette.muted;
    final text = LandingPalette.text;
    return TextButton(
      onPressed: onPressed,
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.focused)
              ? text
              : muted,
        ),
        overlayColor: WidgetStatePropertyAll(
          Colors.white.withValues(alpha: 0.06),
        ),
        minimumSize: const WidgetStatePropertyAll(Size(0, 44)),
        padding: WidgetStatePropertyAll(padding),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(
            fontFamily: AppThemes.fontFamily,
            fontSize: 12.5,
            fontWeight: FontWeight.w400,
            height: 1.45,
          ),
        ),
      ),
      child: icon == null
          ? Text(label)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label),
                const SizedBox(width: 5),
                Icon(icon, size: 13),
              ],
            ),
    );
  }
}
