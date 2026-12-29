/// Desktop build configuration shared by the entrypoint, supervisor and
/// updater.
enum DesktopBuildVariant {
  /// The Flutter client alone, connecting to a server the user already hosts.
  client,

  /// The client plus a private local API and PostgreSQL instance.
  allInOne,
}

const String _desktopVariantDefine = String.fromEnvironment(
  'HODLER_DESKTOP_VARIANT',
  defaultValue: 'client',
);

DesktopBuildVariant desktopBuildVariantFromDefine() =>
    _desktopVariantDefine == 'all_in_one'
    ? DesktopBuildVariant.allInOne
    : DesktopBuildVariant.client;

String desktopVariantSlug(DesktopBuildVariant variant) =>
    variant == DesktopBuildVariant.allInOne ? 'aio' : 'client';
