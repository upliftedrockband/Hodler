// Headless smoke test for the bundled All-in-One stack.
//
// Run from Hodler.Mobile after staging the desktop resources:
//   dart run tool/desktop/smoke_server.dart --resources <staged> --data <tempdir>
import 'dart:async';
import 'dart:io';

import 'package:hodler/core/desktop/desktop_paths.dart';
import 'package:hodler/core/desktop/local_server_controller.dart';

Future<void> main(List<String> args) async {
  String? resources;
  String? data;
  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--resources' && i + 1 < args.length) {
      resources = args[++i];
    } else if (args[i] == '--data' && i + 1 < args.length) {
      data = args[++i];
    }
  }
  if (resources == null || data == null) {
    stderr.writeln(
      'usage: dart run tool/desktop/smoke_server.dart '
      '--resources <dir> --data <dir>',
    );
    exit(64);
  }

  final paths = DesktopPaths(
    os: currentDesktopOs(),
    dataDir: Directory(data).absolute.path,
    resourcesDir: Directory(resources).absolute.path,
  );
  final controller = LocalServerController(paths: paths);
  try {
    await controller.start(
      onProgress: (stage) => stdout.writeln('stage: $stage'),
    );
    final uri = controller.apiUri!;
    stdout.writeln('ready: $uri');
    final client = HttpClient();
    try {
      final request = await client
          .getUrl(uri.resolve('/health/ready'))
          .timeout(const Duration(seconds: 5));
      final response = await request.close().timeout(
        const Duration(seconds: 5),
      );
      await response.drain<void>();
      if (response.statusCode != 200) {
        throw StateError('health check returned ${response.statusCode}');
      }
    } finally {
      client.close(force: true);
    }
    stdout.writeln('smoke test passed');
  } finally {
    await controller.stop();
  }
}
