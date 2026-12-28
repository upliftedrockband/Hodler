import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/desktop/desktop_paths.dart';
import 'package:hodler/core/desktop/local_server_controller.dart';

class _FakeHandle implements DesktopProcessHandle {
  _FakeHandle(this.pid, this.executable);
  final Completer<int> _exit = Completer<int>();
  @override
  final int pid;
  final String executable;
  bool killed = false;

  @override
  Future<int> get exitCode => _exit.future;

  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) {
    killed = true;
    if (!_exit.isCompleted) _exit.complete(0);
    return true;
  }
}

class _FakeRunner implements DesktopProcessRunner {
  final List<String> startedExecutables = [];
  final List<List<String>> startedArguments = [];
  final List<Map<String, String>?> startedEnvironments = [];
  final List<String> ranExecutables = [];
  final List<_FakeHandle> handles = [];
  int _pid = 1000;

  @override
  Future<DesktopProcessHandle> start({
    required String executable,
    required List<String> arguments,
    String? workingDirectory,
    Map<String, String>? environment,
    String? logFile,
    String? logHeader,
  }) async {
    startedExecutables.add(executable);
    startedArguments.add(arguments);
    startedEnvironments.add(environment);
    final handle = _FakeHandle(_pid++, executable);
    handles.add(handle);
    return handle;
  }

  @override
  Future<DesktopCommandResult> run({
    required String executable,
    required List<String> arguments,
    String? workingDirectory,
    Map<String, String>? environment,
  }) async {
    ranExecutables.add(executable);
    if (executable.endsWith('initdb') || executable.endsWith('initdb.exe')) {
      final dataIndex = arguments.indexOf('-D');
      if (dataIndex >= 0 && dataIndex + 1 < arguments.length) {
        final dataDir = Directory(arguments[dataIndex + 1]);
        dataDir.createSync(recursive: true);
        File('${dataDir.path}/PG_VERSION').writeAsStringSync('17\n');
      }
    }
    if (executable.endsWith('pg_ctl') || executable.endsWith('pg_ctl.exe')) {
      for (final handle in handles) {
        if (handle.executable.endsWith('postgres') ||
            handle.executable.endsWith('postgres.exe')) {
          handle.kill();
        }
      }
    }
    return const DesktopCommandResult(exitCode: 0, stdout: '', stderr: '');
  }
}

void _createResourceFiles(DesktopPaths paths) {
  for (final file in [
    paths.apiExecutable,
    paths.postgresExecutable,
    paths.initdbExecutable,
    paths.pgCtlExecutable,
    paths.pgIsReadyExecutable,
    paths.createdbExecutable,
  ]) {
    File(file).parent.createSync(recursive: true);
    File(file).writeAsStringSync('');
  }
}

void main() {
  late Directory root;
  late DesktopPaths paths;
  late _FakeRunner runner;

  setUp(() {
    root = Directory.systemTemp.createTempSync('hodler-local-server-');
    paths = DesktopPaths(
      os: DesktopOs.linux,
      dataDir: '${root.path}/data',
      resourcesDir: '${root.path}/resources',
    );
    _createResourceFiles(paths);
    runner = _FakeRunner();
  });

  tearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });

  test('starts Postgres, creates the database and starts the API', () async {
    final stages = <LocalServerStage>[];
    final ports = [55000, 55001];
    final controller = LocalServerController(
      paths: paths,
      runner: runner,
      healthCheck: (_) async => true,
      freePortAllocator: () async => ports.removeAt(0),
      pollInterval: const Duration(milliseconds: 1),
    );

    await controller.start(onProgress: stages.add);
    addTearDown(controller.stop);

    expect(controller.isRunning, isTrue);
    expect(controller.postgresPort, 55000);
    expect(controller.apiPort, 55001);
    expect(controller.apiUri.toString(), 'http://127.0.0.1:55001');
    expect(
      runner.ranExecutables.any((e) => e.endsWith('initdb')),
      isTrue,
    );
    expect(
      runner.ranExecutables.any((e) => e.endsWith('createdb')),
      isTrue,
    );
    expect(
      runner.startedExecutables.last,
      paths.apiExecutable,
    );
    expect(
      runner.startedExecutables.any((e) => e == paths.postgresExecutable),
      isTrue,
    );

    final apiEnv = runner.startedEnvironments.last!;
    expect(apiEnv['ASPNETCORE_ENVIRONMENT'], 'Production');
    expect(apiEnv['ASPNETCORE_URLS'], 'http://127.0.0.1:55001');
    expect(apiEnv['Registration__Mode'], 'FirstUserOnly');
    expect(apiEnv['HODLER_SECRETS_DIR'], paths.secretsDir);
    expect(
      apiEnv['ConnectionStrings__HodlerDb'],
      contains('Host=127.0.0.1;Port=55000;Database=hodler-db;'),
    );
    expect(File('${paths.secretsDir}/db-password').existsSync(), isTrue);
    expect(stages, contains(LocalServerStage.ready));

    await controller.stop();
    expect(controller.isRunning, isFalse);
    expect(runner.handles.every((handle) => handle.killed), isTrue);
    expect(
      runner.ranExecutables.any((e) => e.endsWith('pg_ctl')),
      isTrue,
    );
  });

  test('reuses the initialized database across restarts', () async {
    final firstPorts = [55000, 55001];
    final first = LocalServerController(
      paths: paths,
      runner: runner,
      healthCheck: (_) async => true,
      freePortAllocator: () async => firstPorts.removeAt(0),
      pollInterval: const Duration(milliseconds: 1),
    );
    await first.start();
    await first.stop();

    final secondPorts = [55002, 55003];
    final second = LocalServerController(
      paths: paths,
      runner: runner,
      healthCheck: (_) async => true,
      freePortAllocator: () async => secondPorts.removeAt(0),
      pollInterval: const Duration(milliseconds: 1),
    );
    await second.start();
    addTearDown(second.stop);

    final initdbRuns = runner.ranExecutables
        .where((e) => e.endsWith('initdb'))
        .length;
    expect(initdbRuns, 1);
    expect(second.postgresPort, 55002);
  });

  test('picks a second port when the API port collides with Postgres', () async {
    final ports = [55000, 55000, 55001];
    final controller = LocalServerController(
      paths: paths,
      runner: runner,
      healthCheck: (_) async => true,
      freePortAllocator: () async => ports.removeAt(0),
      pollInterval: const Duration(milliseconds: 1),
    );
    await controller.start();
    addTearDown(controller.stop);

    expect(controller.postgresPort, 55000);
    expect(controller.apiPort, 55001);
  });

  test('reports missing bundled server files before starting anything', () async {
    File(paths.apiExecutable).deleteSync();
    final controller = LocalServerController(
      paths: paths,
      runner: runner,
      healthCheck: (_) async => true,
      freePortAllocator: () async => 55000,
    );

    await expectLater(
      controller.start(),
      throwsA(
        isA<LocalServerException>().having(
          (e) => e.message,
          'message',
          contains('missing its bundled server files'),
        ),
      ),
    );
    expect(runner.startedExecutables, isEmpty);
  });
}
