import 'package:flutter/material.dart';
import 'package:hodler/core/desktop/desktop_update_service.dart';
import 'package:hodler/core/desktop/desktop_update_ui.dart';
import 'package:hodler/core/utils/dependency_injection.dart';

TransitionBuilder? buildDesktopUpdateAppBuilder() {
  if (!getIt.isRegistered<DesktopUpdateService>()) return null;
  final service = getIt<DesktopUpdateService>();
  return (context, child) => DesktopUpdateBannerHost(
    service: service,
    child: child ?? const SizedBox.shrink(),
  );
}

Widget? buildDesktopUpdateSettingsSection() {
  if (!getIt.isRegistered<DesktopUpdateService>()) return null;
  return DesktopUpdateSection(service: getIt<DesktopUpdateService>());
}
