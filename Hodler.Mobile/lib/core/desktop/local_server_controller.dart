import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:hodler/core/desktop/desktop_paths.dart';

/// Stages of the All-in-One local stack startup, used by the bootstrap screen.
enum LocalServerStage {
  preparing,
  initializingDatabase,
  startingDatabase,
  startingApi,
  waitingForServer,
  ready,
  stopping,
}

typedef LocalServerProgress = void Function(LocalServerStage stage);
typedef DesktopHealthCheck = Future<bool> Function(Uri baseUri);
typedef DesktopFreePortAllocator = Future<int> Function();

class LocalServerException implements Exception {
  LocalServerException(this.message, {this.logsDir});

  final String message;
  final String? logsDir;

  @override
  String toString() => message;
}

class LocalServerAlreadyRunningException extends LocalServerException {
  LocalServerAlreadyRunningException()
    : super('Hodler is already running from this user account.');
}

class DesktopCommandResult {
  const DesktopCommandResult({
    required this.exitCode,
    required this.stdout,
    required this.stderr,
  });

  final int exitCode;
  final String stdout;
  final String stderr;
}

/// A process started by the supervisor. Kept behind an interface so lifecycle
/// tests can drive the controller without launching real Postgres or .NET.
abstract class DesktopProcessHandle {
  int get pid;
  Future<int> get exitCode;
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]);
}

abstract class DesktopProcessRunner {
  Future<DesktopProcessHandle> start({
    required String executable,
    required List<String> arguments,
    String? workingDirectory,
    Map<String, String>? environment,
    String? logFile,
    String? logHeader,
  });

  Future<DesktopCommandResult> run({
    required String executable,
    required List<String> arguments,
    String? workingDirectory,
    Map<String, String>? environment,
  });
}

class IoDesktopProcessHandle implements DesktopProcessHandle {
  IoDesktopProcessHandle(this._process);

  final Process _process;

  @override
  int get pid => _process.pid;

  @override
  Future<int> get exitCode => _process.exitCode;

  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) =>
      _process.kill(signal);
}

class IoDesktopProcessRunner implements DesktopProcessRunner {
  @override
  Future<DesktopProcessHandle> start({
    required String executable,
    required List<String> arguments,
    String? workingDirectory,
    Map<String, String>? environment,
    String? logFile,
    String? logHeader,
  }) async {
    final process = await Process.start(
      executable,
      arguments,
      workingDirectory: workingDirectory,
      environment: environment,
      includeParentEnvironment: true,
    );

    if (logFile != null) {
      final file = File(logFile);
      await file.parent.create(recursive: true);
      final sink = file.openWrite(mode: FileMode.append);
      if (logHeader != null) {
        sink.writeln(logHeader);
      }
      final stdoutSub = process.stdout
          .transform(const Utf8Decoder(allowMalformed: true))
          .listen(sink.write, onError: (_) {});
      final stderrSub = process.stderr
          .transform(const Utf8Decoder(allowMalformed: true))
          .listen(sink.write, onError: (_) {});
      unawaited(
        process.exitCode.then((_) async {
          await stdoutSub.cancel();
          await stderrSub.cancel();
          try {
            await sink.flush();
            await sink.close();
          } catch (_) {
            // Logging must never take down the supervisor.
          }
        }),
      );
    } else {
      process.stdout.drain<void>().ignore();
      process.stderr.drain<void>().ignore();
    }

    return IoDesktopProcessHandle(process);
  }

  @override
  Future<DesktopCommandResult> run({
    required String executable,
    required List<String> arguments,
    String? workingDirectory,
    Map<String, String>? environment,
  }) async {
    final result = await Process.run(
      executable,
      arguments,
      workingDirectory: workingDirectory,
      environment: environment,
      includeParentEnvironment: true,
    );
    return DesktopCommandResult(
      exitCode: result.exitCode,
      stdout: result.stdout is List<int>
          ? utf8.decode(result.stdout as List<int>, allowMalformed: true)
          : '${result.stdout}',
      stderr: result.stderr is List<int>
          ? utf8.decode(result.stderr as List<int>, allowMalformed: true)
          : '${result.stderr}',
    );
  }
}

/// Starts and stops the bundled API and PostgreSQL for an All-in-One desktop
/// install.
///
/// Everything is scoped to one user's app-data directory and bound to
/// `127.0.0.1`; it never shares a port, database role or credential with an
/// existing Hodler server. The first launch initializes a fresh cluster with a
/// random local password; later launches reuse the data directory and secrets.
class LocalServerController {
  LocalServerController({
    required this.paths,
    DesktopProcessRunner? runner,
    DesktopHealthCheck? healthCheck,
    DesktopFreePortAllocator? freePortAllocator,
    this.postgresReadyTimeout = const Duration(seconds: 30),
    this.apiReadyTimeout = const Duration(seconds: 90),
    this.pollInterval = const Duration(milliseconds: 250),
  }) : _runner = runner ?? IoDesktopProcessRunner(),
       _healthCheck = healthCheck ?? _defaultHealthCheck,
       _freePortAllocator = freePortAllocator ?? _defaultFreePort;

  static const String databaseName = 'hodler-db';
  static const String databaseUser = 'postgres';

  final DesktopPaths paths;
  final Duration postgresReadyTimeout;
  final Duration apiReadyTimeout;
  final Duration pollInterval;

  final DesktopProcessRunner _runner;
  final DesktopHealthCheck _healthCheck;
  final DesktopFreePortAllocator _freePortAllocator;

  DesktopProcessHandle? _postgresProcess;
  DesktopProcessHandle? _apiProcess;
  RandomAccessFile? _lockFile;
  bool _postgresExited = false;
  bool _apiExited = false;
  bool _starting = false;
  bool _stopping = false;
  int? _postgresPort;
  int? _apiPort;
  Uri? _apiUri;

  bool get isRunning => _apiUri != null && _apiProcess != null;
  Uri? get apiUri => _apiUri;
  int? get apiPort => _apiPort;
  int? get postgresPort => _postgresPort;

  String get apiLogPath => joinPath([paths.logsDir, 'api.log']);
  String get postgresLogPath => joinPath([paths.logsDir, 'postgres.log']);
  String get initdbLogPath => joinPath([paths.logsDir, 'initdb.log']);

  String get _pgDataDir => joinPath([paths.databaseDir, 'data']);
  String get _dbPasswordPath => joinPath([paths.secretsDir, 'db-password']);

  Future<void> start({LocalServerProgress? onProgress}) async {
    if (_starting || isRunning) return;
    _starting = true;
    onProgress?.call(LocalServerStage.preparing);

    try {
      await paths.ensureDirectories();
      await _acquireSingleInstanceLock();
      _verifyBundledResources();

      final dbPassword = await _loadOrCreateDatabasePassword();
      _postgresPort = await _freePortAllocator();
      _apiPort = await _allocateApiPort(
        exclude: _postgresPort!,
      );

      if (!_isDatabaseInitialized()) {
        onProgress?.call(LocalServerStage.initializingDatabase);
        await _initializeDatabase(dbPassword);
      }

      onProgress?.call(LocalServerStage.startingDatabase);
      await _startPostgres(dbPassword);
      await _waitForPostgres(dbPassword);
      await _prepareDatabase(dbPassword);

      onProgress?.call(LocalServerStage.startingApi);
      await _startApi(dbPassword);

      onProgress?.call(LocalServerStage.waitingForServer);
      _apiUri = Uri.parse('http://127.0.0.1:$_apiPort');
      await _waitForApi();
      onProgress?.call(LocalServerStage.ready);
    } catch (error) {
      try {
        await stop();
      } catch (_) {
        // Keep the original startup failure.
      }
      if (error is LocalServerException) rethrow;
      throw LocalServerException(
        'The local server could not start: $error',
        logsDir: paths.logsDir,
      );
    } finally {
      _starting = false;
    }
  }

  Future<void> stop({LocalServerProgress? onProgress}) async {
    if (_stopping) return;
    _stopping = true;
    try {
      if (_apiProcess != null || _postgresProcess != null) {
        onProgress?.call(LocalServerStage.stopping);
      }
      await _stopApi();
      await _stopPostgres();
      await _releaseSingleInstanceLock();
      _apiUri = null;
    } finally {
      _stopping = false;
    }
  }

  Future<int> _allocateApiPort({required int exclude}) async {
    for (var attempt = 0; attempt < 10; attempt++) {
      final port = await _freePortAllocator();
      if (port != exclude) return port;
    }
    throw LocalServerException(
      'Could not find a free local port for the Hodler API.',
      logsDir: paths.logsDir,
    );
  }

  void _verifyBundledResources() {
    final required = <String>[
      paths.apiExecutable,
      paths.postgresExecutable,
      paths.initdbExecutable,
      paths.pgCtlExecutable,
      paths.pgIsReadyExecutable,
      paths.createdbExecutable,
    ];
    final missing = required.where((path) => !File(path).existsSync()).toList();
    if (missing.isNotEmpty) {
      throw LocalServerException(
        'This All-in-One installation is missing its bundled server files:\n'
        '${missing.join('\n')}',
        logsDir: paths.logsDir,
      );
    }
  }

  Future<void> _acquireSingleInstanceLock() async {
    RandomAccessFile? handle;
    try {
      handle = await File(paths.lockFile).open(mode: FileMode.append);
      await handle.lock(FileLock.exclusive);
      await handle.truncate(0);
      await handle.setPosition(0);
      await handle.writeString('$pid');
      await handle.flush();
      _lockFile = handle;
    } on FileSystemException {
      try {
        await handle?.close();
      } catch (_) {}
      throw LocalServerAlreadyRunningException();
    }
  }

  Future<void> _releaseSingleInstanceLock() async {
    final handle = _lockFile;
    _lockFile = null;
    if (handle == null) return;
    try {
      await handle.unlock();
    } catch (_) {}
    try {
      await handle.close();
    } catch (_) {}
  }

  bool _isDatabaseInitialized() =>
      File(joinPath([_pgDataDir, 'PG_VERSION'])).existsSync();

  Future<String> _loadOrCreateDatabasePassword() async {
    final file = File(_dbPasswordPath);
    if (await file.exists()) {
      final existing = (await file.readAsString()).trim();
      if (existing.isNotEmpty) return existing;
    }
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    final password = base64Url.encode(bytes).replaceAll('=', '');
    await file.parent.create(recursive: true);
    await file.writeAsString('$password\n', flush: true);
    if (!Platform.isWindows) {
      try {
        await Process.run('chmod', ['600', file.path]);
      } catch (_) {
        // Best effort; the file already lives under the user's private data dir.
      }
    }
    return password;
  }

  Future<void> _initializeDatabase(String dbPassword) async {
    final dataDir = Directory(_pgDataDir);
    if (await dataDir.exists()) {
      await dataDir.delete(recursive: true);
    }
    await dataDir.create(recursive: true);

    final passwordFile = File(
      joinPath([paths.databaseDir, 'initdb-password-$pid.tmp']),
    );
    await passwordFile.writeAsString('$dbPassword\n', flush: true);
    try {
      final result = await _runner.run(
        executable: paths.initdbExecutable,
        arguments: [
          '-D',
          _pgDataDir,
          '-U',
          databaseUser,
          '--auth=scram-sha-256',
          '--pwfile=${passwordFile.path}',
          '--encoding=UTF8',
          '--locale=C',
        ],
        environment: _postgresEnvironment(),
      );
      await _appendLog(
        initdbLogPath,
        'initdb exit ${result.exitCode}\n${result.stdout}${result.stderr}',
      );
      if (result.exitCode != 0) {
        throw LocalServerException(
          'Could not initialize the local database.\n${result.stderr.trim()}',
          logsDir: paths.logsDir,
        );
      }
    } finally {
      if (await passwordFile.exists()) {
        await passwordFile.delete();
      }
    }
  }

  Future<void> _startPostgres(String dbPassword) async {
    _postgresExited = false;
    final arguments = <String>[
      '-D',
      _pgDataDir,
      '-p',
      '$_postgresPort',
      '-c',
      'listen_addresses=127.0.0.1',
      if (!Platform.isWindows) ...['-c', 'unix_socket_directories=${paths.socketsDir}'],
      '-c',
      'shared_buffers=64MB',
      '-c',
      'max_connections=20',
      '-c',
      'logging_collector=off',
    ];

    _postgresProcess = await _runner.start(
      executable: paths.postgresExecutable,
      arguments: arguments,
      environment: _postgresEnvironment(password: dbPassword),
      logFile: postgresLogPath,
      logHeader: '\n===== ${DateTime.now().toIso8601String()} postgres =====',
    );
    unawaited(
      _postgresProcess!.exitCode.then((_) {
        _postgresExited = true;
      }),
    );
  }

  Future<void> _waitForPostgres(String dbPassword) async {
    final deadline = DateTime.now().add(postgresReadyTimeout);
    while (DateTime.now().isBefore(deadline)) {
      if (_postgresExited) {
        throw LocalServerException(
          'The local database stopped during startup. See $postgresLogPath.',
          logsDir: paths.logsDir,
        );
      }
      final result = await _runner.run(
        executable: paths.pgIsReadyExecutable,
        arguments: [
          '-h',
          '127.0.0.1',
          '-p',
          '$_postgresPort',
          '-U',
          databaseUser,
          '-d',
          'postgres',
        ],
        environment: _postgresEnvironment(password: dbPassword),
      );
      if (result.exitCode == 0) return;
      await Future<void>.delayed(pollInterval);
    }
    throw LocalServerException(
      'The local database did not become ready in time. See $postgresLogPath.',
      logsDir: paths.logsDir,
    );
  }

  Future<void> _prepareDatabase(String dbPassword) async {
    final result = await _runner.run(
      executable: paths.createdbExecutable,
      arguments: [
        '-h',
        '127.0.0.1',
        '-p',
        '$_postgresPort',
        '-U',
        databaseUser,
        '-w',
        databaseName,
      ],
      environment: _postgresEnvironment(password: dbPassword),
    );
    final output = '${result.stdout}${result.stderr}'.toLowerCase();
    if (result.exitCode != 0 && !output.contains('already exists')) {
      await _appendLog(
        postgresLogPath,
        'createdb exit ${result.exitCode}\n${result.stdout}${result.stderr}',
      );
      throw LocalServerException(
        'Could not create the local Hodler database.\n${result.stderr.trim()}',
        logsDir: paths.logsDir,
      );
    }
  }

  Future<void> _startApi(String dbPassword) async {
    _apiExited = false;
    final env = <String, String>{
      'ASPNETCORE_ENVIRONMENT': 'Production',
      'ASPNETCORE_URLS': 'http://127.0.0.1:$_apiPort',
      'ConnectionStrings__HodlerDb': _connectionString(dbPassword),
      'HODLER_SECRETS_DIR': paths.secretsDir,
      'Secrets__Directory': paths.secretsDir,
      'Registration__Mode': 'FirstUserOnly',
      'ForwardedHeaders__Enabled': 'false',
      'Swagger__Enabled': 'false',
      'DOTNET_NOLOGO': '1',
    };
    _apiProcess = await _runner.start(
      executable: paths.apiExecutable,
      arguments: const [],
      workingDirectory: paths.apiWorkingDirectory,
      environment: env,
      logFile: apiLogPath,
      logHeader: '\n===== ${DateTime.now().toIso8601String()} api =====',
    );
    unawaited(
      _apiProcess!.exitCode.then((_) {
        _apiExited = true;
      }),
    );
  }

  String _connectionString(String dbPassword) =>
      'Host=127.0.0.1;Port=$_postgresPort;Database=$databaseName;'
      'Username=$databaseUser;Password=$dbPassword;Pooling=true;'
      'Timeout=15;Command Timeout=60';

  Future<void> _waitForApi() async {
    final deadline = DateTime.now().add(apiReadyTimeout);
    while (DateTime.now().isBefore(deadline)) {
      if (_apiExited) {
        throw LocalServerException(
          'The Hodler server stopped during startup. See $apiLogPath.',
          logsDir: paths.logsDir,
        );
      }
      if (await _healthCheck(_apiUri!)) return;
      await Future<void>.delayed(pollInterval);
    }
    throw LocalServerException(
      'The Hodler server did not become ready in time. See $apiLogPath.',
      logsDir: paths.logsDir,
    );
  }

  Future<void> _stopApi() async {
    final process = _apiProcess;
    _apiProcess = null;
    if (process == null) return;
    try {
      process.kill();
      await process.exitCode.timeout(
        const Duration(seconds: 8),
        onTimeout: () {
          process.kill(ProcessSignal.sigkill);
          return -1;
        },
      );
    } catch (_) {
      // The process may already be gone.
    }
  }

  Future<void> _stopPostgres() async {
    final process = _postgresProcess;
    _postgresProcess = null;
    if (process == null) return;
    try {
      await _runner
          .run(
            executable: paths.pgCtlExecutable,
            arguments: ['-D', _pgDataDir, '-m', 'fast', '-w', 'stop'],
            environment: _postgresEnvironment(),
          )
          .timeout(const Duration(seconds: 20));
    } catch (_) {
      // Fall through to terminating the process directly.
    }
    try {
      await process.exitCode.timeout(
        const Duration(seconds: 8),
        onTimeout: () {
          process.kill(Platform.isWindows
              ? ProcessSignal.sigterm
              : ProcessSignal.sigint);
          return -1;
        },
      );
    } catch (_) {
      // The process may already be gone.
    }
  }

  Map<String, String> _postgresEnvironment({String? password}) {
    final env = <String, String>{};
    final pathKey = Platform.isWindows ? 'Path' : 'PATH';
    final existingPath = Platform.environment[pathKey] ?? '';
    final binDir = joinPath([paths.resourcesDir, 'postgres', 'bin']);
    env[pathKey] = existingPath.isEmpty ? binDir : '$binDir$separator$existingPath';
    if (Platform.isLinux) {
      final existing = Platform.environment['LD_LIBRARY_PATH'] ?? '';
      env['LD_LIBRARY_PATH'] = existing.isEmpty
          ? paths.postgresLibDir
          : '${paths.postgresLibDir}$separator$existing';
    } else if (Platform.isMacOS) {
      final existing = Platform.environment['DYLD_LIBRARY_PATH'] ?? '';
      env['DYLD_LIBRARY_PATH'] = existing.isEmpty
          ? paths.postgresLibDir
          : '${paths.postgresLibDir}$separator$existing';
    }
    if (password != null) env['PGPASSWORD'] = password;
    return env;
  }

  String get separator => Platform.isWindows ? ';' : ':';

  Future<void> _appendLog(String path, String text) async {
    try {
      final file = File(path);
      await file.parent.create(recursive: true);
      await file.writeAsString(
        '\n===== ${DateTime.now().toIso8601String()} =====\n$text\n',
        mode: FileMode.append,
        flush: true,
      );
    } catch (_) {
      // Logging is diagnostic only.
    }
  }

  static Future<int> _defaultFreePort() async {
    final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = socket.port;
    await socket.close();
    return port;
  }

  static Future<bool> _defaultHealthCheck(Uri baseUri) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 2);
    try {
      final request = await client
          .getUrl(baseUri.resolve('/health/ready'))
          .timeout(const Duration(seconds: 3));
      final response = await request.close().timeout(
        const Duration(seconds: 3),
      );
      await response.drain<void>();
      return response.statusCode == 200;
    } catch (_) {
      return false;
    } finally {
      client.close(force: true);
    }
  }
}
