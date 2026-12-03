/// Decides whether a launch starts on the public landing page.
///
/// On web the landing page is the front door until the visitor asks for the
/// app: `/home` always opens it, and the bare app entry opens it unless the
/// address carries `?app=1` (the PWA start URL and the explicit app entry).
/// Android has no landing page.
bool shouldStartOnLanding({
  required bool isWeb,
  required bool onLandingRoute,
  required bool appRequested,
}) {
  if (!isWeb) return false;
  if (onLandingRoute) return true;
  return !appRequested;
}
