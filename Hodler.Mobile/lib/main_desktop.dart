import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hodler/core/desktop/desktop_core.dart';
import 'package:hodler/core/desktop/desktop_paths.dart';
import 'package:hodler/core/desktop/desktop_runtime_host.dart';
import 'package:hodler/core/desktop/desktop_startup_screen.dart';
import 'package:hodler/core/desktop/desktop_update_gate.dart';
import 'package:hodler/core/desktop/desktop_update_installer.dart';
import 'package:hodler/core/desktop/desktop_update_service.dart';
import 'package:hodler/core/desktop/local_server_controller.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/embedded_server.dart';
import 'package:hodler/core/utils/url_strategy.dart';
import 'package:hodler/main.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Desktop entrypoint used by the Windows, Linux and macOS releases.
///
/// The client-only variant opens the normal server-selection flow. The
/// All-in-One variant boots the bundled PostgreSQL and Hodler API first, binds
/// the client to the loopback API, then opens the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final variant = desktopBuildVariantFromDefine();
  final paths = DesktopPaths.resolve();

  if (variant == DesktopBuildVariant.allInOne) {
    runApp(
      _DesktopAllInOneApp(variant: variant, paths: paths),
    );
    return;
  }

  setRuntimeEmbeddedServerUri(null);
  configureUrlStrategy();
  await registerServices();
  final updateService = await _createUpdateService(
    paths: paths,
    variant: variant,
  );
  getIt.registerSingleton<DesktopUpdateService>(updateService);
  runApp(
    DesktopRuntimeHost(
      child: HodlerApp(builder: buildDesktopUpdateAppBuilder()),
    ),
  );
  unawaited(updateService.checkForUpdates());
}

Future<DesktopUpdateService> _createUpdateService({
  required DesktopPaths paths,
  required DesktopBuildVariant variant,
  Future<void> Function()? stopLocalServices,
}) async {
  var version = '0.0.0';
  try {
    final info = await PackageInfo.fromPlatform();
    if (info.version.trim().isNotEmpty) version = info.version.trim();
  } catch (_) {
    // Fall back to the placeholder; the update check still compares safely.
  }
  final target = detectDesktopUpdateTarget();
  return DesktopUpdateService(
    paths: paths,
    currentVersion: version,
    installer: PlatformDesktopUpdateInstaller(
      variant: variant,
      target: target,
    ),
    client: HttpDesktopReleaseClient(),
    stopLocalServices: stopLocalServices,
    quitApp: () => exit(0),
  );
}

class _DesktopAllInOneApp extends StatefulWidget {
  const _DesktopAllInOneApp({required this.variant, required this.paths});

  final DesktopBuildVariant variant;
  final DesktopPaths paths;

  @override
  State<_DesktopAllInOneApp> createState() => _DesktopAllInOneAppState();
}

class _DesktopAllInOneAppState extends State<_DesktopAllInOneApp> {
  late final LocalServerController _controller = LocalServerController(
    paths: widget.paths,
  );
  LocalServerStage _stage = LocalServerStage.preparing;
  String? _error;
  String? _logsDir;
  Widget? _readyApp;
  bool _starting = false;
  bool _servicesRegistered = false;
  DesktopUpdateService? _updateService;

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  Future<void> _start() async {
    if (_starting) return;
    _starting = true;
    if (mounted) {
      setState(() {
        _error = null;
        _logsDir = null;
        _stage = LocalServerStage.preparing;
      });
    }
    try {
      await _controller.start(
        onProgress: (stage) {
          if (!mounted) return;
          setState(() => _stage = stage);
        },
      );
      final apiUri = _controller.apiUri;
      if (apiUri == null) {
        throw LocalServerException(
          'The local server did not report its address.',
          logsDir: widget.paths.logsDir,
        );
      }
      setRuntimeEmbeddedServerUri(apiUri.toString());
      configureUrlStrategy();
      if (!_servicesRegistered) {
        await registerServices();
        _servicesRegistered = true;
      }
      if (!getIt.isRegistered<DesktopUpdateService>()) {
        final updateService = await _createUpdateService(
          paths: widget.paths,
          variant: widget.variant,
          stopLocalServices: _controller.stop,
        );
        getIt.registerSingleton<DesktopUpdateService>(updateService);
        _updateService = updateService;
      } else {
        _updateService = getIt<DesktopUpdateService>();
      }
      _installSignalHandlers();
      final ready = DesktopRuntimeHost(
        onExitRequested: _controller.stop,
        child: HodlerApp(builder: buildDesktopUpdateAppBuilder()),
      );
      if (!mounted) return;
      setState(() => _readyApp = ready);
      unawaited(_updateService?.checkForUpdates());
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = '$error';
        _logsDir = error is LocalServerException
            ? error.logsDir ?? widget.paths.logsDir
            : widget.paths.logsDir;
      });
    } finally {
      _starting = false;
    }
  }

  void _installSignalHandlers() {
    if (Platform.isWindows) return;
    for (final signal in [ProcessSignal.sigint, ProcessSignal.sigterm]) {
      signal.watch().listen((_) async {
        await _controller.stop();
        exit(0);
      });
    }
  }

  Future<void> _quit() async {
    await _controller.stop();
    exit(0);
  }

  @override
  Widget build(BuildContext context) {
    final ready = _readyApp;
    if (ready != null) return ready;
    return DesktopStartupScreen(
      stage: _stage,
      error: _error,
      logsDir: _logsDir,
      onRetry: _start,
      onQuit: _quit,
    );
  }
}
