import 'package:hodler/core/desktop/desktop_core.dart';
import 'package:hodler/core/desktop/desktop_paths.dart';

/// Which Linux package the running installation came from. The updater
/// replaces an AppImage in place, while a .deb update is handed to apt.
enum DesktopLinuxFlavor { appImage, deb }

class DesktopUpdateTarget {
  const DesktopUpdateTarget({
    required this.os,
    required this.arch,
    this.linuxFlavor = DesktopLinuxFlavor.deb,
  });

  final DesktopOs os;

  /// `x64` or `arm64`.
  final String arch;
  final DesktopLinuxFlavor linuxFlavor;
}

/// Canonical release asset name shared by the packaging workflow and the
/// updater. Keep in sync with `tool/desktop/package.sh` / the release workflow.
String desktopReleaseAssetName({
  required DesktopBuildVariant variant,
  required DesktopUpdateTarget target,
}) {
  final edition = desktopVariantSlug(variant);
  switch (target.os) {
    case DesktopOs.windows:
      return 'hodler-$edition-windows-${target.arch}-setup.exe';
    case DesktopOs.linux:
      final extension = target.linuxFlavor == DesktopLinuxFlavor.appImage
          ? 'AppImage'
          : 'deb';
      return 'hodler-$edition-linux-${target.arch}.$extension';
    case DesktopOs.macos:
      return 'hodler-$edition-macos-${target.arch}.dmg';
  }
}

const String desktopChecksumsAssetName = 'SHA256SUMS.txt';

class DesktopReleaseAsset {
  const DesktopReleaseAsset({
    required this.name,
    required this.url,
    this.size,
  });

  final String name;
  final String url;
  final int? size;
}

class DesktopReleaseInfo {
  const DesktopReleaseInfo({
    required this.version,
    required this.tagName,
    required this.releaseUrl,
    required this.assets,
    required this.checksums,
  });

  final String version;
  final String tagName;
  final String releaseUrl;
  final Map<String, DesktopReleaseAsset> assets;

  /// Asset filename -> lower-case SHA-256 hex.
  final Map<String, String> checksums;
}

/// Parses the GitHub `/releases/latest` JSON plus the release's checksum file.
DesktopReleaseInfo parseDesktopRelease(
  Map<String, dynamic> json, {
  Map<String, String> checksums = const {},
}) {
  final tag = (json['tag_name'] as String? ?? '').trim();
  if (tag.isEmpty) {
    throw const FormatException('The release is missing a tag name.');
  }
  final assetsJson = json['assets'];
  final assets = <String, DesktopReleaseAsset>{};
  if (assetsJson is List) {
    for (final raw in assetsJson) {
      if (raw is! Map) continue;
      final name = raw['name'];
      final url = raw['browser_download_url'];
      if (name is! String || url is! String) continue;
      final size = raw['size'];
      assets[name] = DesktopReleaseAsset(
        name: name,
        url: url,
        size: size is int ? size : null,
      );
    }
  }
  return DesktopReleaseInfo(
    version: _normalizeVersion(tag),
    tagName: tag,
    releaseUrl: json['html_url'] as String? ?? '',
    assets: assets,
    checksums: checksums,
  );
}

Map<String, String> parseSha256Sums(String text) {
  final result = <String, String>{};
  for (final rawLine in text.split(RegExp(r'\r?\n'))) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    final match = RegExp(r'^([0-9a-fA-F]{64})\s+\*?(.+)$').firstMatch(line);
    if (match == null) continue;
    final hash = match.group(1)!.toLowerCase();
    final name = match.group(2)!.trim().replaceAll('\\', '/');
    final baseName = name.contains('/') ? name.split('/').last : name;
    result[baseName] = hash;
  }
  return result;
}

String _normalizeVersion(String tag) {
  final trimmed = tag.trim();
  return trimmed.startsWith('v') || trimmed.startsWith('V')
      ? trimmed.substring(1)
      : trimmed;
}

/// Compares dotted versions. Build metadata (`+N`) is ignored; a pre-release
/// sorts below the matching stable release.
int compareDesktopVersions(String a, String b) {
  List<String> parts(String value) {
    final withoutBuild = value.trim().split('+').first;
    return withoutBuild.split('-');
  }

  final aParts = parts(a);
  final bParts = parts(b);
  final aCore = aParts.first.split('.');
  final bCore = bParts.first.split('.');
  final length = aCore.length > bCore.length ? aCore.length : bCore.length;
  for (var i = 0; i < length; i++) {
    final aValue = i < aCore.length ? int.tryParse(aCore[i]) ?? 0 : 0;
    final bValue = i < bCore.length ? int.tryParse(bCore[i]) ?? 0 : 0;
    if (aValue != bValue) return aValue.compareTo(bValue);
  }
  final aPre = aParts.length > 1 ? aParts.sublist(1).join('-') : '';
  final bPre = bParts.length > 1 ? bParts.sublist(1).join('-') : '';
  if (aPre.isEmpty && bPre.isEmpty) return 0;
  if (aPre.isEmpty) return 1;
  if (bPre.isEmpty) return -1;
  return aPre.compareTo(bPre);
}
