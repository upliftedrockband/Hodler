import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hodler/core/utils/link_launcher.dart';
import 'package:hodler/features/landing/presentation/landing_style.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Latest published GitHub release tag, injected at build time by
/// `tool/build_landing_site.sh` (for example `v1.2.5`). When empty, links fall
/// back to GitHub's `releases/latest` redirect.
const String latestDesktopReleaseTag = String.fromEnvironment(
  'HODLER_LATEST_DESKTOP_TAG',
  defaultValue: '',
);

const String _releasesUrl =
    'https://github.com/upliftedrockband/Hodler/releases';

enum DesktopDownloadOs { windows, macos, linux }

enum DesktopDownloadArch { x64, arm64 }

enum DesktopDownloadEdition { allInOne, client }

enum DesktopLinuxPackage { deb, appImage }

DesktopDownloadOs detectDesktopDownloadOs(TargetPlatform platform) =>
    switch (platform) {
      TargetPlatform.macOS => DesktopDownloadOs.macos,
      TargetPlatform.linux => DesktopDownloadOs.linux,
      _ => DesktopDownloadOs.windows,
    };

DesktopDownloadArch defaultDesktopDownloadArch(DesktopDownloadOs os) =>
    os == DesktopDownloadOs.macos
    ? DesktopDownloadArch.arm64
    : DesktopDownloadArch.x64;

List<DesktopDownloadArch> desktopArchesFor(DesktopDownloadOs os) =>
    os == DesktopDownloadOs.linux
    ? const [DesktopDownloadArch.x64]
    : const [DesktopDownloadArch.x64, DesktopDownloadArch.arm64];

/// Canonical release asset name, kept in sync with
/// `desktopReleaseAssetName` in `lib/core/desktop/desktop_release_info.dart`.
String desktopDownloadAssetName({
  required DesktopDownloadEdition edition,
  required DesktopDownloadOs os,
  required DesktopDownloadArch arch,
  DesktopLinuxPackage linuxPackage = DesktopLinuxPackage.deb,
}) {
  final slug = edition == DesktopDownloadEdition.allInOne ? 'aio' : 'client';
  return switch (os) {
    DesktopDownloadOs.windows => 'hodler-$slug-windows-${arch.name}-setup.exe',
    DesktopDownloadOs.macos => 'hodler-$slug-macos-${arch.name}.dmg',
    DesktopDownloadOs.linux =>
      'hodler-$slug-linux-${arch.name}.${linuxPackage == DesktopLinuxPackage.deb ? 'deb' : 'AppImage'}',
  };
}

String desktopDownloadUrl({required String asset, required String releaseTag}) {
  final tag = releaseTag.trim();
  final base = tag.isEmpty
      ? '$_releasesUrl/latest/download'
      : '$_releasesUrl/download/${Uri.encodeComponent(tag)}';
  return '$base/${Uri.encodeComponent(asset)}';
}

String desktopChecksumsUrl(String releaseTag) =>
    desktopDownloadUrl(asset: 'SHA256SUMS.txt', releaseTag: releaseTag);

String desktopReleaseUrl(String releaseTag) {
  final tag = releaseTag.trim();
  return tag.isEmpty
      ? '$_releasesUrl/latest'
      : '$_releasesUrl/tag/${Uri.encodeComponent(tag)}';
}

String desktopReleaseVersionLabel(String releaseTag) {
  final tag = releaseTag.trim();
  if (tag.isEmpty) return '';
  return tag.startsWith('v') || tag.startsWith('V') ? tag : 'v$tag';
}

/// "Get the desktop app": the landing's first distribution row. The selected
/// platform defaults to the visitor's OS and both editions stay one tap away.
class DesktopDownloadsSection extends StatefulWidget {
  const DesktopDownloadsSection({
    super.key,
    this.releaseTag = latestDesktopReleaseTag,
    this.initialOs,
    this.onOpenLink,
  });

  final String releaseTag;

  /// Test override; production follows the running platform.
  final DesktopDownloadOs? initialOs;

  /// Test hook for external links; production opens the system browser.
  final ValueChanged<String>? onOpenLink;

  @override
  State<DesktopDownloadsSection> createState() =>
      _DesktopDownloadsSectionState();
}

class _DesktopDownloadsSectionState extends State<DesktopDownloadsSection> {
  late DesktopDownloadOs _os;
  late DesktopDownloadArch _arch;

  @override
  void initState() {
    super.initState();
    _os = widget.initialOs ?? detectDesktopDownloadOs(defaultTargetPlatform);
    _arch = defaultDesktopDownloadArch(_os);
  }

  void _selectOs(DesktopDownloadOs os) {
    if (os == _os) return;
    setState(() {
      _os = os;
      final arches = desktopArchesFor(os);
      if (!arches.contains(_arch)) {
        _arch = defaultDesktopDownloadArch(os);
      }
    });
  }

  void _selectArch(DesktopDownloadArch arch) {
    if (arch == _arch) return;
    setState(() => _arch = arch);
  }

  void _open(BuildContext context, String url) {
    final onOpenLink = widget.onOpenLink;
    if (onOpenLink != null) {
      onOpenLink(url);
      return;
    }
    openExternalLink(context, url);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final layout = LandingLayout.of(context);

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.landingDesktopTitle,
            style: LandingText.h3(
              context,
            ).copyWith(fontSize: layout.compact ? 21 : 24),
          ),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Text(
            l10n.landingDesktopBody,
            style: LandingText.body(context).copyWith(fontSize: 14.5),
          ),
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: layout.compact ? 28 : 36),
      child: layout.wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 4, child: copy),
                const SizedBox(width: 72),
                Expanded(flex: 7, child: _buildPanel(context, l10n)),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                copy,
                const SizedBox(height: 22),
                _buildPanel(context, l10n),
              ],
            ),
    );
  }

  Widget _buildPanel(BuildContext context, AppLocalizations l10n) {
    final releaseTag = widget.releaseTag;
    final versionLabel = desktopReleaseVersionLabel(releaseTag);
    final arches = desktopArchesFor(_os);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _VersionPill(
              label: versionLabel.isEmpty
                  ? l10n.landingDesktopLatestRelease
                  : l10n.landingDesktopLatestVersion(versionLabel),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _DesktopChoiceChip(
              key: const Key('desktop-os-windows'),
              label: l10n.landingDesktopWindows,
              selected: _os == DesktopDownloadOs.windows,
              onTap: () => _selectOs(DesktopDownloadOs.windows),
            ),
            _DesktopChoiceChip(
              key: const Key('desktop-os-macos'),
              label: l10n.landingDesktopMacos,
              selected: _os == DesktopDownloadOs.macos,
              onTap: () => _selectOs(DesktopDownloadOs.macos),
            ),
            _DesktopChoiceChip(
              key: const Key('desktop-os-linux'),
              label: l10n.landingDesktopLinux,
              selected: _os == DesktopDownloadOs.linux,
              onTap: () => _selectOs(DesktopDownloadOs.linux),
            ),
          ],
        ),
        if (arches.length > 1) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final arch in arches)
                _DesktopChoiceChip(
                  key: Key('desktop-arch-${arch.name}'),
                  label: arch == DesktopDownloadArch.x64
                      ? l10n.landingDesktopArchX64
                      : l10n.landingDesktopArchArm64,
                  selected: _arch == arch,
                  onTap: () => _selectArch(arch),
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final wideCards = constraints.maxWidth >= 520;
            final allInOne = _EditionCard(
              edition: DesktopDownloadEdition.allInOne,
              title: l10n.landingDesktopAllInOneTitle,
              badge: l10n.landingDesktopRecommended,
              body: l10n.landingDesktopAllInOneBody,
              os: _os,
              arch: _arch,
              releaseTag: releaseTag,
              onOpenLink: (url) => _open(context, url),
            );
            final client = _EditionCard(
              edition: DesktopDownloadEdition.client,
              title: l10n.landingDesktopClientTitle,
              body: l10n.landingDesktopClientBody,
              os: _os,
              arch: _arch,
              releaseTag: releaseTag,
              onOpenLink: (url) => _open(context, url),
            );
            if (wideCards) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: allInOne),
                  const SizedBox(width: 12),
                  Expanded(child: client),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [allInOne, const SizedBox(height: 12), client],
            );
          },
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 4,
          children: [
            LandingTextLink(
              label: l10n.landingDesktopChecksums,
              icon: Icons.verified_outlined,
              onPressed: () => _open(context, desktopChecksumsUrl(releaseTag)),
            ),
            LandingTextLink(
              label: l10n.landingDesktopAllReleases,
              icon: Icons.arrow_outward,
              onPressed: () => _open(context, desktopReleaseUrl(releaseTag)),
            ),
          ],
        ),
      ],
    );
  }
}

class _VersionPill extends StatelessWidget {
  const _VersionPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('desktop-latest-version'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: LandingPalette.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: LandingPalette.accent.withValues(alpha: 0.34),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.new_releases_outlined,
            size: 14,
            color: LandingPalette.accent,
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: LandingText.small.copyWith(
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

class _DesktopChoiceChip extends StatelessWidget {
  const _DesktopChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          overlayColor: WidgetStatePropertyAll(
            Colors.white.withValues(alpha: 0.05),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            decoration: BoxDecoration(
              color: selected
                  ? LandingPalette.accent.withValues(alpha: 0.14)
                  : LandingPalette.panel,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected
                    ? LandingPalette.accent.withValues(alpha: 0.65)
                    : LandingPalette.hairlineStrong,
              ),
            ),
            child: Text(
              label,
              style: LandingText.small.copyWith(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? LandingPalette.text : LandingPalette.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EditionCard extends StatelessWidget {
  const _EditionCard({
    required this.edition,
    required this.title,
    required this.body,
    required this.os,
    required this.arch,
    required this.releaseTag,
    required this.onOpenLink,
    this.badge,
  });

  final DesktopDownloadEdition edition;
  final String title;
  final String? badge;
  final String body;
  final DesktopDownloadOs os;
  final DesktopDownloadArch arch;
  final String releaseTag;
  final ValueChanged<String> onOpenLink;

  @override
  Widget build(BuildContext context) {
    String assetName(DesktopLinuxPackage linuxPackage) =>
        desktopDownloadAssetName(
          edition: edition,
          os: os,
          arch: arch,
          linuxPackage: linuxPackage,
        );

    String downloadUrl(String asset) =>
        desktopDownloadUrl(asset: asset, releaseTag: releaseTag);

    final editionKey = edition == DesktopDownloadEdition.allInOne
        ? 'aio'
        : 'client';
    final isLinux = os == DesktopDownloadOs.linux;
    final format = os == DesktopDownloadOs.windows ? '.exe' : '.dmg';
    final asset = assetName(DesktopLinuxPackage.deb);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: LandingPalette.panel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LandingPalette.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: LandingText.h3(context).copyWith(fontSize: 18),
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: LandingPalette.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge!.toUpperCase(),
                    style: LandingText.label.copyWith(
                      fontSize: 9,
                      letterSpacing: 0.7,
                      color: LandingPalette.accent,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 9),
          Text(body, style: LandingText.body(context).copyWith(fontSize: 13.5)),
          const SizedBox(height: 16),
          if (isLinux) ...[
            _downloadButton(
              key: Key('desktop-download-$editionKey-deb'),
              format: '.deb',
              url: downloadUrl(assetName(DesktopLinuxPackage.deb)),
            ),
            const SizedBox(height: 8),
            _downloadButton(
              key: Key('desktop-download-$editionKey-appImage'),
              format: 'AppImage',
              url: downloadUrl(assetName(DesktopLinuxPackage.appImage)),
              secondary: true,
            ),
            const SizedBox(height: 10),
            Text(
              '${assetName(DesktopLinuxPackage.deb)}\n${assetName(DesktopLinuxPackage.appImage)}',
              style: LandingText.mono(
                10.5,
                color: LandingPalette.muted,
              ).copyWith(height: 1.5),
            ),
          ] else ...[
            _downloadButton(
              key: Key('desktop-download-$editionKey-primary'),
              format: format,
              url: downloadUrl(asset),
            ),
            const SizedBox(height: 10),
            Text(
              asset,
              style: LandingText.mono(10.5, color: LandingPalette.muted),
            ),
          ],
        ],
      ),
    );
  }

  Widget _downloadButton({
    required Key key,
    required String format,
    required String url,
    bool secondary = false,
  }) {
    return Builder(
      builder: (context) => LandingButton(
        key: key,
        label: AppLocalizations.of(context)!.landingDesktopDownload(format),
        icon: Icons.download_rounded,
        variant: secondary
            ? LandingButtonVariant.secondary
            : LandingButtonVariant.primary,
        expand: true,
        onPressed: () => onOpenLink(url),
      ),
    );
  }
}
