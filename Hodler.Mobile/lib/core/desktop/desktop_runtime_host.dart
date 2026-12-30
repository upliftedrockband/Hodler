import 'dart:ui' show AppExitResponse;

import 'package:flutter/material.dart';

/// Intercepts desktop window close so the All-in-One stack can stop cleanly
/// before the process exits, and restores the window close when there is no
/// local stack (client-only builds).
class DesktopRuntimeHost extends StatefulWidget {
  const DesktopRuntimeHost({
    super.key,
    required this.child,
    this.onExitRequested,
  });

  final Widget child;
  final Future<void> Function()? onExitRequested;

  @override
  State<DesktopRuntimeHost> createState() => _DesktopRuntimeHostState();
}

class _DesktopRuntimeHostState extends State<DesktopRuntimeHost> {
  AppLifecycleListener? _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onExitRequested: () async {
        await widget.onExitRequested?.call();
        return AppExitResponse.exit;
      },
    );
  }

  @override
  void dispose() {
    _listener?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
