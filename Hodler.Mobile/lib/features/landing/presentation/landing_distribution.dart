import 'package:flutter/material.dart';
import 'package:hodler/core/constants/app_links.dart';
import 'package:hodler/core/utils/link_launcher.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/landing/presentation/landing_style.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Whether a distribution channel can be used today or is still on its way.
enum DistributionStatus { available, planned }

/// One place Hodler can be obtained from: an Android source, a one-click host
/// or a self-hosted app store.
///
/// The mark is bundled under `assets/images/distribution/` (see
/// `assets/ATTRIBUTION.md`); nothing is fetched at runtime, so the page works
/// under the image's CSP and on the static site alike.
@immutable
class DistributionChannel {
  const DistributionChannel({
    required this.name,
    required this.asset,
    this.url,
    this.status = DistributionStatus.available,
  }) : assert(
         status == DistributionStatus.planned || url != null,
         'An available channel needs a destination.',
       );

  const DistributionChannel.planned({required this.name, required this.asset})
    : url = null,
      status = DistributionStatus.planned;

  final String name;
  final String asset;
  final String? url;
  final DistributionStatus status;

  bool get isAvailable => status == DistributionStatus.available;
}

/// The public catalogue the landing page renders. Keep it in step with the
/// install section of the README and `docs/deploy/app-stores.md`: a channel
/// moves from planned to available only once its listing is live.
class DistributionCatalog {
  const DistributionCatalog._();

  static const _dir = 'assets/images/distribution';

  static const mobile = <DistributionChannel>[
    DistributionChannel(
      name: 'GitHub',
      asset: '$_dir/github.png',
      url: AppLinks.githubReleases,
    ),
    DistributionChannel(
      name: 'Obtainium',
      asset: '$_dir/obtainium.png',
      url: AppLinks.obtainium,
    ),
    DistributionChannel.planned(name: 'F-Droid', asset: '$_dir/fdroid.png'),
    DistributionChannel.planned(name: 'Zapstore', asset: '$_dir/zapstore.png'),
  ];

  static const oneClick = <DistributionChannel>[
    DistributionChannel(
      name: 'Zenith',
      asset: '$_dir/zenith.png',
      url: AppLinks.zenith,
    ),
    DistributionChannel.planned(
      name: 'TryDirect',
      asset: '$_dir/trydirect.png',
    ),
    DistributionChannel.planned(name: 'PikaPods', asset: '$_dir/pikapods.png'),
  ];

  static const appStores = <DistributionChannel>[
    DistributionChannel(
      name: 'Umbrel',
      asset: '$_dir/umbrel.png',
      url: AppLinks.umbrelCommunityStore,
    ),
    DistributionChannel(
      name: 'Start9',
      asset: '$_dir/start9.png',
      url: AppLinks.start9Community,
    ),
    DistributionChannel.planned(name: 'CasaOS', asset: '$_dir/casaos.png'),
    DistributionChannel.planned(name: 'Dokploy', asset: '$_dir/dokploy.png'),
    DistributionChannel.planned(
      name: 'Cosmos Cloud',
      asset: '$_dir/cosmos.png',
    ),
  ];
}

/// "Get Hodler": every route to a running Hodler, as three ruled rows — the
/// Android app, one-click hosts and self-hosted app stores. Each row keeps its
/// explanation in the left column and its badges on the right, the same 4/7
/// split the FAQ uses, so the section reads as part of the page's editorial
/// rhythm rather than a grid of equal cards.
class DistributionSection extends StatelessWidget {
  const DistributionSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final layout = LandingLayout.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.landingGetTitle, style: LandingText.h2(context)),
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Text(l10n.landingGetBody, style: LandingText.lead(context)),
        ),
        SizedBox(height: layout.compact ? 8 : 16),
        _DistributionRow(
          title: l10n.landingGetMobileTitle,
          body: l10n.landingGetMobileBody,
          badgeLabel: l10n.landingBadgeGetItOn,
          channels: DistributionCatalog.mobile,
        ),
        const LandingRule(),
        _DistributionRow(
          title: l10n.landingGetDeployTitle,
          body: l10n.landingGetDeployBody,
          badgeLabel: l10n.landingBadgeDeployOn,
          channels: DistributionCatalog.oneClick,
          footer: _InlineLink(
            label: l10n.landingPikaPodsVote,
            url: AppLinks.pikaPodsVote,
          ),
        ),
        const LandingRule(),
        _DistributionRow(
          title: l10n.landingGetStoresTitle,
          body: l10n.landingGetStoresBody,
          badgeLabel: l10n.landingBadgeAvailableOn,
          channels: DistributionCatalog.appStores,
        ),
      ],
    );
  }
}

class _DistributionRow extends StatelessWidget {
  const _DistributionRow({
    required this.title,
    required this.body,
    required this.badgeLabel,
    required this.channels,
    this.footer,
  });

  final String title;
  final String body;
  final String badgeLabel;
  final List<DistributionChannel> channels;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final layout = LandingLayout.of(context);

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: LandingText.h3(context).copyWith(
              fontSize: layout.compact ? 21 : 24,
            ),
          ),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Text(
            body,
            style: LandingText.body(context).copyWith(fontSize: 14.5),
          ),
        ),
        if (footer != null) ...[const SizedBox(height: 8), footer!],
      ],
    );

    final badges = _BadgeGrid(label: badgeLabel, channels: channels);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: layout.compact ? 28 : 36),
      child: layout.wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 4, child: copy),
                const SizedBox(width: 72),
                Expanded(flex: 7, child: badges),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [copy, const SizedBox(height: 22), badges],
            ),
    );
  }
}

/// How many badges a row of [count] places side by side when at most
/// [maxColumns] fit. The widest layout wins unless a narrower one leaves fewer
/// empty cells in the last row: four badges sit two by two rather than three
/// and a lone orphan, five sit three and two.
@visibleForTesting
int badgeColumnsFor(int count, int maxColumns) {
  final widest = maxColumns < count ? maxColumns : count;
  if (widest <= 1) return 1;
  int emptyCells(int columns) => (count / columns).ceil() * columns - count;
  var best = widest;
  for (var columns = widest - 1; columns >= 2; columns--) {
    if (emptyCells(columns) < emptyCells(best)) best = columns;
  }
  return best;
}

/// Badges at one shared width. Up to three fit across a wide row, two from
/// 440px, one on a narrow phone; within that limit the grid picks the column
/// count that leaves the fewest empty cells, so four badges sit two by two
/// instead of three and a lone orphan.
class _BadgeGrid extends StatelessWidget {
  const _BadgeGrid({required this.label, required this.channels});

  static const _gap = 12.0;

  final String label;
  final List<DistributionChannel> channels;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final maxColumns = width >= 660 ? 3 : (width >= 440 ? 2 : 1);
        final columns = badgeColumnsFor(channels.length, maxColumns);
        // Every row shares the width of a full-width cell, so the badges line
        // up from row to row even where a row wraps earlier.
        final badgeWidth = (width - _gap * (maxColumns - 1)) / maxColumns;
        final gridWidth = badgeWidth * columns + _gap * (columns - 1);
        return SizedBox(
          width: gridWidth,
          child: Wrap(
            spacing: _gap,
            runSpacing: _gap,
            children: [
              for (final channel in channels)
                SizedBox(
                  width: badgeWidth,
                  child: DistributionBadge(channel: channel, label: label),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// A store badge in the page's own material: the channel's mark as an app
/// icon, a small action line ("Get it on") over the channel's name, and an
/// outward arrow because the tap leaves Hodler. A planned channel keeps its
/// place in the row but drops the border, desaturates its mark, reads
/// "Coming soon" and is not a control.
class DistributionBadge extends StatefulWidget {
  const DistributionBadge({
    super.key,
    required this.channel,
    required this.label,
  });

  final DistributionChannel channel;

  /// The action line for an available channel ("Get it on", "Deploy on").
  final String label;

  @override
  State<DistributionBadge> createState() => _DistributionBadgeState();
}

class _DistributionBadgeState extends State<DistributionBadge> {
  bool _hovered = false;
  bool _focused = false;

  static const _radius = 14.0;

  /// Zeroes saturation so a planned channel's mark reads as "not yet" without
  /// redrawing the brand.
  static const _desaturate = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final channel = widget.channel;
    final available = channel.isAvailable;
    final active = available && (_hovered || _focused);

    Widget mark = ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.asset(
        channel.asset,
        width: 40,
        height: 40,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      ),
    );
    if (!available) {
      mark = Opacity(
        opacity: 0.55,
        child: ColorFiltered(colorFilter: _desaturate, child: mark),
      );
    }

    final content = Row(
      children: [
        mark,
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                (available ? widget.label : l10n.landingBadgeComingSoon)
                    .toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: LandingText.label.copyWith(
                  fontSize: 10,
                  letterSpacing: 0.8,
                  color: available
                      ? LandingPalette.text.withValues(alpha: 0.66)
                      : LandingPalette.muted,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                channel.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppThemes.fontFamily,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                  letterSpacing: -0.2,
                  color: available
                      ? LandingPalette.text
                      : LandingPalette.text.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
        ),
        if (available) ...[
          const SizedBox(width: 8),
          AnimatedSlide(
            offset: active ? const Offset(0.12, -0.12) : Offset.zero,
            duration: MediaQuery.maybeOf(context)?.disableAnimations ?? false
                ? Duration.zero
                : const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            child: Icon(
              Icons.arrow_outward,
              size: 17,
              color: active ? LandingPalette.accent : LandingPalette.muted,
            ),
          ),
        ],
      ],
    );

    final decoration = BoxDecoration(
      color: available
          ? (active ? LandingPalette.raised : LandingPalette.panel)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(_radius),
      border: Border.all(
        color: available
            ? (active
                  ? LandingPalette.text.withValues(alpha: 0.42)
                  : LandingPalette.hairlineStrong)
            : LandingPalette.hairline,
      ),
    );

    final body = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: decoration,
      child: content,
    );

    if (!available) {
      return Semantics(
        container: true,
        label: '${channel.name}, ${l10n.landingBadgeComingSoon}',
        child: ExcludeSemantics(child: body),
      );
    }

    return Semantics(
      container: true,
      link: true,
      button: true,
      label: '${widget.label} ${channel.name}',
      child: ExcludeSemantics(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => openExternalLink(context, channel.url!),
            onHover: (value) => setState(() => _hovered = value),
            onFocusChange: (value) => setState(() => _focused = value),
            borderRadius: BorderRadius.circular(_radius),
            overlayColor: WidgetStatePropertyAll(
              Colors.white.withValues(alpha: 0.04),
            ),
            child: body,
          ),
        ),
      ),
    );
  }
}

/// A quiet outbound text link that sits inside a row's copy column.
class _InlineLink extends StatelessWidget {
  const _InlineLink({required this.label, required this.url});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => openExternalLink(context, url),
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
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(label)),
          const SizedBox(width: 7),
          const Icon(
            Icons.arrow_outward,
            size: 15,
            color: LandingPalette.accent,
          ),
        ],
      ),
    );
  }
}
