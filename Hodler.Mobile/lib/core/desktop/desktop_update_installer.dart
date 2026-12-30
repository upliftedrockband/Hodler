import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:hodler/core/desktop/desktop_core.dart';
import 'package:hodler/core/desktop/desktop_paths.dart';
import 'package:hodler/core/desktop/desktop_release_info.dart';
import 'package:hodler/core/desktop/desktop_update_service.dart';

DesktopUpdateTarget detectDesktopUpdateTarget() {
  final os = currentDesktopOs();
  final arch = switch (Abi.current()) {
    Abi.windowsX64 || Abi.linuxX64 || Abi.macosX64 => 'x64',
    Abi.windowsArm64 || Abi.linuxArm64 || Abi.macosArm64 => 'arm64',
    _ => throw UnsupportedError(
      'Unsupported desktop architecture: ${Abi.current()}',
    ),
  };
  final linuxFlavor =
      os == DesktopOs.linux && (Platform.environment['APPIMAGE'] ?? '').isNotEmpty
      ? DesktopLinuxFlavor.appImage
      : DesktopLinuxFlavor.deb;
  return DesktopUpdateTarget(
    os: os,
    arch: arch,
    linuxFlavor: linuxFlavor,
  );
}

/// Starts a detached platform helper that waits for this process to exit,
/// installs the downloaded package and relaunches Hodler.
class PlatformDesktopUpdateInstaller implements DesktopUpdateInstaller {
  PlatformDesktopUpdateInstaller({
    required this.variant,
    required this.target,
    String? executablePath,
  }) : _executablePath = executablePath ?? Platform.resolvedExecutable;

  final DesktopBuildVariant variant;
  final DesktopUpdateTarget target;
  final String _executablePath;

  @override
  String get assetName =>
      desktopReleaseAssetName(variant: variant, target: target);

  @override
  Future<void> apply({
    required DesktopReleaseInfo release,
    required DesktopReleaseAsset asset,
    required File downloadedFile,
    required String expectedSha256,
  }) async {
    switch (target.os) {
      case DesktopOs.windows:
        await _applyWindows(downloadedFile);
      case DesktopOs.macos:
        await _applyMacos(downloadedFile);
      case DesktopOs.linux:
        if (target.linuxFlavor == DesktopLinuxFlavor.appImage) {
          await _applyAppImage(downloadedFile);
        } else {
          await _applyDeb(downloadedFile);
        }
    }
  }

  Future<void> _applyWindows(File installerFile) async {
    final script = File(
      joinPath([installerFile.parent.path, 'install-update.cmd']),
    );
    final scriptBody = '''
@echo off
setlocal
:wait
tasklist /FI "PID eq $pid" 2>nul | find "$pid" >nul
if not errorlevel 1 (
  timeout /t 1 /nobreak >nul
  goto wait
)
start "" /wait "${installerFile.path}" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART
''';
    await script.writeAsString(scriptBody);
    final comspec = Platform.environment['ComSpec'] ?? 'cmd.exe';
    await Process.start(
      comspec,
      ['/c', script.path],
      mode: ProcessStartMode.detached,
    );
  }

  Future<void> _applyMacos(File dmg) async {
    final appPath = _macAppBundlePath();
    final script = File(joinPath([dmg.parent.path, 'install-update.sh']));
    final body = '''
#!/bin/bash
set -e
PID=$pid
APP=${_shellQuote(appPath)}
DMG=${_shellQuote(dmg.path)}
while kill -0 "\$PID" 2>/dev/null; do sleep 0.2; done
MNT=\$(mktemp -d /tmp/hodler-update.XXXXXX)
cleanup() { hdiutil detach "\$MNT" >/dev/null 2>&1 || true; rm -rf "\$MNT"; }
trap cleanup EXIT
hdiutil attach "\$DMG" -nobrowse -readonly -noautoopen -mountpoint "\$MNT" >/dev/null
SRC=\$(find "\$MNT" -maxdepth 1 -name '*.app' -print -quit)
if [ -z "\$SRC" ]; then exit 1; fi
rm -rf "\$APP.new" "\$APP.old"
ditto "\$SRC" "\$APP.new"
hdiutil detach "\$MNT" >/dev/null 2>&1 || true
rm -rf "\$MNT"
mv "\$APP" "\$APP.old"
if mv "\$APP.new" "\$APP"; then
  rm -rf "\$APP.old"
else
  mv "\$APP.old" "\$APP"
  exit 1
fi
open "\$APP"
''';
    await script.writeAsString(body);
    await Process.start(
      '/bin/bash',
      [script.path],
      mode: ProcessStartMode.detached,
    );
  }

  Future<void> _applyAppImage(File downloaded) async {
    final envPath = Platform.environment['APPIMAGE'];
    final targetPath = (envPath != null && envPath.isNotEmpty)
        ? envPath
        : _executablePath;
    final targetFile = File(targetPath);
    final parent = targetFile.parent;
    await parent.create(recursive: true);
    final staged = File('$targetPath.new');
    if (await staged.exists()) {
      await staged.delete();
    }
    await downloaded.copy(staged.path);
    final script = File(joinPath([downloaded.parent.path, 'install-update.sh']));
    final body = '''
#!/bin/bash
set -e
PID=$pid
TARGET=${_shellQuote(targetPath)}
NEW=${_shellQuote(staged.path)}
while kill -0 "\$PID" 2>/dev/null; do sleep 0.2; done
chmod +x "\$NEW"
mv -f "\$TARGET" "\$TARGET.old" 2>/dev/null || true
mv -f "\$NEW" "\$TARGET"
chmod +x "\$TARGET"
rm -f "\$TARGET.old"
nohup "\$TARGET" >/dev/null 2>&1 &
''';
    await script.writeAsString(body);
    await Process.start(
      '/bin/bash',
      [script.path],
      mode: ProcessStartMode.detached,
    );
  }

  Future<void> _applyDeb(File deb) async {
    final pkexec = Platform.environment['PATH']
        ?.split(':')
        .any((entry) => File(joinPath([entry, 'pkexec'])).existsSync());
    final hasPkexec = pkexec == true || File('/usr/bin/pkexec').existsSync();
    if (!hasPkexec) {
      throw StateError(
        'pkexec is required to install the .deb update. Download the package '
        'from GitHub Releases instead.',
      );
    }
    final relaunchPath = _executablePath;
    final script = File(joinPath([deb.parent.path, 'install-update.sh']));
    final body = '''
#!/bin/bash
set -e
PID=$pid
DEB=${_shellQuote(deb.path)}
while kill -0 "\$PID" 2>/dev/null; do sleep 0.2; done
pkexec env DEBIAN_FRONTEND=noninteractive apt-get install -y "\$DEB"
nohup ${_shellQuote(relaunchPath)} >/dev/null 2>&1 &
''';
    await script.writeAsString(body);
    await Process.start(
      '/bin/bash',
      [script.path],
      mode: ProcessStartMode.detached,
    );
  }

  String _macAppBundlePath() {
    var directory = File(_executablePath).parent;
    while (true) {
      if (directory.path.endsWith('.app')) return directory.path;
      final parent = directory.parent;
      if (parent.path == directory.path) {
        throw StateError('Hodler is not running from a macOS app bundle.');
      }
      directory = parent;
    }
  }

  static String _shellQuote(String value) =>
      "'${value.replaceAll("'", "'\\''")}'";
}
