import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/desktop/desktop_paths.dart';
import 'package:hodler/core/utils/embedded_server.dart';

void main() {
  test('resolves per-user data and bundle paths on each desktop OS', () {
    final windows = DesktopPaths.resolve(
      os: DesktopOs.windows,
      environment: {'LOCALAPPDATA': '/tmp/hodler-local'},
      executablePath: '/tmp/hodler-install/hodler.exe',
    );
    expect(windows.dataDir, '/tmp/hodler-local/Hodler');
    expect(windows.resourcesDir, '/tmp/hodler-install');
    expect(windows.apiExecutable, endsWith('Hodler.ApiService.exe'));
    expect(windows.initdbExecutable, endsWith('initdb.exe'));

    final mac = DesktopPaths.resolve(
      os: DesktopOs.macos,
      environment: {'HOME': '/Users/ada'},
      executablePath:
          '/Applications/Hodler.app/Contents/MacOS/Hodler',
    );
    expect(mac.dataDir, '/Users/ada/Library/Application Support/Hodler');
    expect(mac.resourcesDir, '/Applications/Hodler.app/Contents/Resources');
    expect(mac.apiExecutable, endsWith('backend/Hodler.ApiService'));
    expect(mac.postgresExecutable, endsWith('postgres/bin/postgres'));

    final linux = DesktopPaths.resolve(
      os: DesktopOs.linux,
      environment: {
        'HOME': '/home/ada',
        'XDG_DATA_HOME': '/home/ada/.local/share',
      },
      executablePath: '/opt/hodler/hodler',
    );
    expect(linux.dataDir, '/home/ada/.local/share/hodler');
    expect(linux.resourcesDir, '/opt/hodler');
    expect(linux.logsDir, endsWith('/logs'));
    expect(linux.secretsDir, endsWith('/secrets'));
  });

  test('linux falls back to ~/.local/share when XDG_DATA_HOME is unset', () {
    final linux = DesktopPaths.resolve(
      os: DesktopOs.linux,
      environment: {'HOME': '/home/ada'},
      executablePath: '/opt/hodler/hodler',
    );
    expect(linux.dataDir, '/home/ada/.local/share/hodler');
  });

  test('runtime embedded server override trims a trailing slash', () {
    setRuntimeEmbeddedServerUri('http://127.0.0.1:51234/');
    expect(embeddedServerUriOrNull(), 'http://127.0.0.1:51234');
    setRuntimeEmbeddedServerUri(null);
    expect(embeddedServerUriOrNull(), isNull);
  });
}
