import 'dart:io';

/// The operating systems the desktop releases target.
enum DesktopOs { windows, linux, macos }

/// Path layout for a desktop installation.
///
/// [dataDir] is the per-user directory for mutable state (the laptop database,
/// generated secrets, logs and updater scratch files). [resourcesDir] is the
/// read-only directory that holds the bundled backend and PostgreSQL for
/// All-in-One builds (the app directory on Windows/Linux, `Contents/Resources`
/// inside the macOS `.app`).
class DesktopPaths {
  const DesktopPaths({
    required this.os,
    required this.dataDir,
    required this.resourcesDir,
  });

  final DesktopOs os;
  final String dataDir;
  final String resourcesDir;

  String get logsDir => joinPath([dataDir, 'logs']);
  String get secretsDir => joinPath([dataDir, 'secrets']);
  String get databaseDir => joinPath([dataDir, 'db']);
  String get socketsDir => joinPath([dataDir, 'sockets']);
  String get lockFile => joinPath([dataDir, 'app.lock']);
  String get updateStateFile => joinPath([dataDir, 'update-state.json']);
  String get updateTempDir => joinPath([dataDir, 'updates']);

  String get _pgBin => joinPath([resourcesDir, 'postgres', 'bin']);
  String get postgresExecutable => joinPath([_pgBin, _exe('postgres')]);
  String get initdbExecutable => joinPath([_pgBin, _exe('initdb')]);
  String get pgCtlExecutable => joinPath([_pgBin, _exe('pg_ctl')]);
  String get pgIsReadyExecutable => joinPath([_pgBin, _exe('pg_isready')]);
  String get createdbExecutable => joinPath([_pgBin, _exe('createdb')]);
  String get postgresLibDir => joinPath([resourcesDir, 'postgres', 'lib']);

  String get apiExecutable => joinPath([
    resourcesDir,
    'backend',
    os == DesktopOs.windows ? 'Hodler.ApiService.exe' : 'Hodler.ApiService',
  ]);

  String get apiWorkingDirectory => joinPath([resourcesDir, 'backend']);

  String _exe(String name) => os == DesktopOs.windows ? '$name.exe' : name;

  /// Resolves the real installation paths for the current process.
  ///
  /// The optional arguments exist so path layout can be tested without
  /// changing `Platform`/`Platform.environment`.
  static DesktopPaths resolve({
    DesktopOs? os,
    Map<String, String>? environment,
    String? executablePath,
  }) {
    final env = environment ?? Platform.environment;
    final currentOs = os ?? currentDesktopOs();
    final executable = executablePath ?? Platform.resolvedExecutable;
    final executableDir = File(executable).parent.path;

    final resourcesDir = currentOs == DesktopOs.macos
        ? _normalizePath(joinPath([executableDir, '..', 'Resources']))
        : executableDir;

    final dataDir = switch (currentOs) {
      DesktopOs.windows => joinPath([
        _nonEmpty(env['LOCALAPPDATA']) ??
            joinPath([
              _nonEmpty(env['USERPROFILE']) ?? Directory.current.path,
              'AppData',
              'Local',
            ]),
        'Hodler',
      ]),
      DesktopOs.macos => joinPath([
        _nonEmpty(env['HOME']) ?? Directory.current.path,
        'Library',
        'Application Support',
        'Hodler',
      ]),
      DesktopOs.linux => joinPath([
        _nonEmpty(env['XDG_DATA_HOME']) ??
            joinPath([
              _nonEmpty(env['HOME']) ?? Directory.current.path,
              '.local',
              'share',
            ]),
        'hodler',
      ]),
    };

    return DesktopPaths(
      os: currentOs,
      dataDir: dataDir,
      resourcesDir: resourcesDir,
    );
  }

  Future<void> ensureDirectories() async {
    for (final directory in [
      dataDir,
      logsDir,
      secretsDir,
      databaseDir,
      socketsDir,
      updateTempDir,
    ]) {
      await Directory(directory).create(recursive: true);
    }
  }
}

DesktopOs currentDesktopOs() {
  if (Platform.isWindows) return DesktopOs.windows;
  if (Platform.isMacOS) return DesktopOs.macos;
  return DesktopOs.linux;
}

String joinPath(List<String> parts) {
  final separator = Platform.pathSeparator;
  final cleaned = <String>[];
  for (final part in parts) {
    if (part.isEmpty) continue;
    if (cleaned.isEmpty) {
      cleaned.add(part);
      continue;
    }
    final withoutLeading = part.startsWith(separator)
        ? part.substring(1)
        : part;
    cleaned.add(withoutLeading.endsWith(separator)
        ? withoutLeading.substring(0, withoutLeading.length - 1)
        : withoutLeading);
  }
  return cleaned.join(separator);
}

String _normalizePath(String path) {
  final result = <String>[];
  for (final segment in path.split(Platform.pathSeparator)) {
    if (segment.isEmpty || segment == '.') continue;
    if (segment == '..') {
      if (result.isNotEmpty && result.last != '..') {
        result.removeLast();
      } else {
        result.add(segment);
      }
    } else {
      result.add(segment);
    }
  }
  final prefix = path.startsWith(Platform.pathSeparator)
      ? Platform.pathSeparator
      : '';
  return '$prefix${result.join(Platform.pathSeparator)}';
}

String? _nonEmpty(String? value) =>
    value == null || value.trim().isEmpty ? null : value;
