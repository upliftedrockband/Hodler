#!/usr/bin/env bash
# Builds one Linux desktop edition (.deb + AppImage).
# Usage: tools/desktop/package_linux.sh <aio|client> [x64]
set -euo pipefail

VARIANT="${1:-aio}"
ARCH="${2:-x64}"
case "$VARIANT" in
  aio) DEFINE="all_in_one"; EDITION_NAME="Hodler"; PACKAGE_NAME="hodler-aio" ;;
  client) DEFINE="client"; EDITION_NAME="Hodler Client"; PACKAGE_NAME="hodler-client" ;;
  *) echo "usage: $0 <aio|client> [x64]" >&2; exit 64 ;;
esac
if [ "$ARCH" != "x64" ]; then
  echo "Linux packaging currently targets x64, got: $ARCH" >&2
  exit 64
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
MOBILE="$ROOT/Hodler.Mobile"
OUT_DIR="${DESKTOP_OUT_DIR:-$ROOT/build/desktop-linux}"
WORK="$OUT_DIR/work-$VARIANT"
PAYLOAD="$WORK/app"
DIST="$OUT_DIR"

VERSION="$(sed -n 's/^version:[[:space:]]*\([0-9][0-9.]*\)+\([0-9][0-9]*\).*/\1/p' "$MOBILE/pubspec.yaml" | head -n1)"
if [ -z "$VERSION" ]; then
  echo "Could not read version from Hodler.Mobile/pubspec.yaml" >&2
  exit 1
fi

rm -rf "$WORK"
mkdir -p "$PAYLOAD" "$DIST"

echo "==> Building Flutter Linux desktop app ($VARIANT $VERSION)"
(
  cd "$MOBILE"
  flutter pub get
  flutter build linux --release --target lib/main_desktop.dart \
    "--dart-define=HODLER_DESKTOP_VARIANT=$DEFINE"
)
BUNDLE="$MOBILE/build/linux/x64/release/bundle"
if [ ! -x "$BUNDLE/hodler" ]; then
  echo "Flutter Linux bundle missing at $BUNDLE" >&2
  exit 1
fi
cp -a "$BUNDLE"/. "$PAYLOAD"/

if [ "$VARIANT" = "aio" ]; then
  echo "==> Staging API and PostgreSQL"
  python3 "$ROOT/tools/desktop/stage_backend.py" --rid linux-x64 --output "$PAYLOAD/backend"
  python3 "$ROOT/tools/desktop/stage_postgres.py" --target linux-x64 --output "$PAYLOAD/postgres"
fi
cp "$ROOT/LICENSE" "$PAYLOAD/LICENSE"
if [ -f "$MOBILE/THIRD_PARTY_NOTICES.md" ]; then
  cp "$MOBILE/THIRD_PARTY_NOTICES.md" "$PAYLOAD/THIRD_PARTY_NOTICES.md"
fi

if [ "$VARIANT" = "aio" ] && [ "${RUN_SMOKE_TEST:-1}" = "1" ]; then
  echo "==> Smoke-testing bundled API + PostgreSQL"
  SMOKE_DATA="$WORK/smoke-data"
  rm -rf "$SMOKE_DATA"
  (
    cd "$MOBILE"
    dart run tool/desktop/smoke_server.dart \
      --resources "$PAYLOAD" --data "$SMOKE_DATA"
  )
fi

# --- AppImage payload additions ---
cat > "$PAYLOAD/AppRun" <<'EOF'
#!/bin/sh
HERE="$(dirname "$(readlink -f "$0")")"
exec "$HERE/hodler" "$@"
EOF
chmod +x "$PAYLOAD/AppRun"
cp "$ROOT/deploy/assets/icon-512.png" "$PAYLOAD/hodler.png"
cat > "$PAYLOAD/hodler.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=$EDITION_NAME
Comment=Self-hosted Bitcoin portfolio tracker
Exec=hodler
Icon=hodler
Terminal=false
Categories=Office;Finance;
StartupWMClass=app.upliftedrockband.hodler
EOF

# --- Debian package ---
DEBROOT="$WORK/deb"
mkdir -p "$DEBROOT/DEBIAN" "$DEBROOT/opt/hodler" "$DEBROOT/usr/bin" \
  "$DEBROOT/usr/share/applications" \
  "$DEBROOT/usr/share/icons/hicolor/512x512/apps"
cp -a "$PAYLOAD"/. "$DEBROOT/opt/hodler/"
ln -s /opt/hodler/hodler "$DEBROOT/usr/bin/hodler"
cp "$ROOT/deploy/assets/icon-512.png" \
  "$DEBROOT/usr/share/icons/hicolor/512x512/apps/hodler.png"
cp "$PAYLOAD/hodler.desktop" "$DEBROOT/usr/share/applications/hodler.desktop"
INSTALLED_SIZE="$(du -sk "$DEBROOT/opt/hodler" | awk '{print $1}')"
cat > "$DEBROOT/DEBIAN/control" <<EOF
Package: $PACKAGE_NAME
Version: $VERSION
Section: finance
Priority: optional
Architecture: amd64
Installed-Size: $INSTALLED_SIZE
Depends: libgtk-3-0, libsecret-1-0
Maintainer: Hodler <noreply@hodlerapp.eu>
Homepage: https://hodlerapp.eu
Description: $EDITION_NAME - self-hosted Bitcoin portfolio tracker
EOF
DEB_OUT="$DIST/hodler-$VARIANT-linux-$ARCH.deb"
dpkg-deb --root-owner-group --build "$DEBROOT" "$DEB_OUT"
echo "built $DEB_OUT"

# --- AppImage ---
if [ "${SKIP_APPIMAGE:-0}" != "1" ]; then
  TOOL_DIR="$ROOT/Hodler.Mobile/build/desktop-cache/appimage"
  TOOL="$TOOL_DIR/appimagetool-x86_64.AppImage"
  mkdir -p "$TOOL_DIR"
  if [ ! -x "$TOOL" ]; then
    echo "==> Downloading appimagetool"
    curl -fsSL -o "$TOOL" \
      https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage
    chmod +x "$TOOL"
  fi
  APPIMAGE_OUT="$DIST/hodler-$VARIANT-linux-$ARCH.AppImage"
  rm -f "$APPIMAGE_OUT"
  APPIMAGE_EXTRACT_AND_RUN=1 ARCH=x86_64 "$TOOL" "$PAYLOAD" "$APPIMAGE_OUT"
  echo "built $APPIMAGE_OUT"
fi
