import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/desktop/desktop_core.dart';
import 'package:hodler/core/desktop/desktop_paths.dart';
import 'package:hodler/core/desktop/desktop_release_info.dart';

void main() {
  test('release asset names cover both editions and every target', () {
    String name(
      DesktopBuildVariant variant,
      DesktopUpdateTarget target,
    ) => desktopReleaseAssetName(variant: variant, target: target);

    expect(
      name(
        DesktopBuildVariant.allInOne,
        const DesktopUpdateTarget(os: DesktopOs.windows, arch: 'x64'),
      ),
      'hodler-aio-windows-x64-setup.exe',
    );
    expect(
      name(
        DesktopBuildVariant.allInOne,
        const DesktopUpdateTarget(os: DesktopOs.windows, arch: 'arm64'),
      ),
      'hodler-aio-windows-arm64-setup.exe',
    );
    expect(
      name(
        DesktopBuildVariant.client,
        const DesktopUpdateTarget(os: DesktopOs.windows, arch: 'arm64'),
      ),
      'hodler-client-windows-arm64-setup.exe',
    );
    expect(
      name(
        DesktopBuildVariant.allInOne,
        const DesktopUpdateTarget(
          os: DesktopOs.linux,
          arch: 'x64',
          linuxFlavor: DesktopLinuxFlavor.appImage,
        ),
      ),
      'hodler-aio-linux-x64.AppImage',
    );
    expect(
      name(
        DesktopBuildVariant.client,
        const DesktopUpdateTarget(
          os: DesktopOs.linux,
          arch: 'x64',
          linuxFlavor: DesktopLinuxFlavor.deb,
        ),
      ),
      'hodler-client-linux-x64.deb',
    );
    expect(
      name(
        DesktopBuildVariant.allInOne,
        const DesktopUpdateTarget(os: DesktopOs.macos, arch: 'arm64'),
      ),
      'hodler-aio-macos-arm64.dmg',
    );
  });

  test('parses release metadata and checksum files', () {
    final release = parseDesktopRelease(
      {
        'tag_name': 'v1.3.4',
        'html_url': 'https://github.com/upliftedrockband/Hodler/releases/tag/v1.3.4',
        'assets': [
          {
            'name': 'hodler-aio-linux-x64.deb',
            'browser_download_url':
                'https://github.com/upliftedrockband/Hodler/releases/download/v1.3.4/hodler-aio-linux-x64.deb',
            'size': 123,
          },
        ],
      },
      checksums: parseSha256Sums(
        '${'a' * 64}  hodler-aio-linux-x64.deb\n'
        '${'b' * 64} *hodler-aio-windows-x64-setup.exe\n',
      ),
    );

    expect(release.version, '1.3.4');
    expect(release.tagName, 'v1.3.4');
    expect(release.assets.keys, ['hodler-aio-linux-x64.deb']);
    expect(release.checksums['hodler-aio-linux-x64.deb'], 'a' * 64);
    expect(
      release.checksums['hodler-aio-windows-x64-setup.exe'],
      'b' * 64,
    );
  });

  test('compares dotted versions and pre-releases', () {
    expect(compareDesktopVersions('1.3.0', '1.2.9'), greaterThan(0));
    expect(compareDesktopVersions('1.2.2', '1.2.2'), 0);
    expect(compareDesktopVersions('1.2.2', '1.2.1'), greaterThan(0));
    expect(compareDesktopVersions('1.2.2-dev.1', '1.2.2'), lessThan(0));
    expect(compareDesktopVersions('1.2.2+6', '1.2.2+7'), 0);
  });
}
