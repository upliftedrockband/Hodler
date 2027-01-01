#!/usr/bin/env bash
# Builds one macOS desktop edition (.dmg). Run on a runner matching the target
# architecture (macos-15 for arm64, macos-15-intel for x64).
# Usage: tools/desktop/package_macos.sh <aio|client> <arm64|x64>
set -euo pipefail

VARIANT="${1:-aio}"
ARCH="${2:-arm64}"
case "$VARIANT" in
  aio) DEFINE="all_in_one"; EDITION_NAME="Hodler" ;;
  client) DEFINE="client"; EDITION_NAME="Hodler Client" ;;
  *) echo "usage: $0 <aio|client> <arm64|x64>" >&2; exit 64 ;;
esac
case "$ARCH" in
  arm64) RID="osx-arm64" ;;
  x64) RID="osx-x64" ;;
  *) echo "unsupported macOS arch: $ARCH" >&2; exit 64 ;;
esac

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
MOBILE="$ROOT/Hodler.Mobile"
OUT_DIR="${DESKTOP_OUT_DIR:-$ROOT/build/desktop-macos}"
WORK="$OUT_DIR/work-$VARIANT-$ARCH"
DIST="$OUT_DIR"

VERSION="$(sed -n 's/^version:[[:space:]]*\([0-9][0-9.]*\)+\([0-9][0-9]*\).*/\1/p' "$MOBILE/pubspec.yaml" | head -n1)"
if [ -z "$VERSION" ]; then
  echo "Could not read version from Hodler.Mobile/pubspec.yaml" >&2
  exit 1
fi

rm -rf "$WORK"
mkdir -p "$WORK" "$DIST"

echo "==> Building Flutter macOS desktop app ($VARIANT $ARCH $VERSION)"
(
  cd "$MOBILE"
  flutter pub get
  flutter build macos --release --target lib/main_desktop.dart \
    "--dart-define=HODLER_DESKTOP_VARIANT=$DEFINE"
)
BUILT_APP="$MOBILE/build/macos/Build/Products/Release/Hodler.app"
if [ ! -d "$BUILT_APP" ]; then
  echo "Flutter macOS app missing at $BUILT_APP" >&2
  exit 1
fi
APP="$WORK/$EDITION_NAME.app"
ditto "$BUILT_APP" "$APP"

if [ "$VARIANT" = "aio" ]; then
  echo "==> Staging API and PostgreSQL"
  python3 "$ROOT/tools/desktop/stage_backend.py" --rid "$RID" \
    --output "$APP/Contents/Resources/backend"
  python3 "$ROOT/tools/desktop/stage_postgres.py" --target "macos-$ARCH" \
    --output "$APP/Contents/Resources/postgres"

  if [ "${RUN_SMOKE_TEST:-1}" = "1" ]; then
    echo "==> Smoke-testing bundled API + PostgreSQL"
    SMOKE_DATA="$WORK/smoke-data"
    rm -rf "$SMOKE_DATA"
    (
      cd "$MOBILE"
      dart run tool/desktop/smoke_server.dart \
        --resources "$APP/Contents/Resources" --data "$SMOKE_DATA"
    )
  fi
fi
cp "$ROOT/LICENSE" "$APP/Contents/Resources/LICENSE"
if [ -f "$MOBILE/THIRD_PARTY_NOTICES.md" ]; then
  cp "$MOBILE/THIRD_PARTY_NOTICES.md" \
    "$APP/Contents/Resources/THIRD_PARTY_NOTICES.md"
fi

# Unsigned local builds use an ad-hoc signature so Apple Silicon can run them.
# Notarization can be enabled later when a Developer ID is available.
xattr -cr "$APP" || true
codesign --force --deep --sign - "$APP"

DMG_STAGE="$WORK/dmg"
rm -rf "$DMG_STAGE"
mkdir -p "$DMG_STAGE"
ditto "$APP" "$DMG_STAGE/$EDITION_NAME.app"
ln -s /Applications "$DMG_STAGE/Applications"
DMG_OUT="$DIST/hodler-$VARIANT-macos-$ARCH.dmg"
rm -f "$DMG_OUT"
# hdiutil occasionally fails with "Resource busy" on hosted macOS runners.
# Clean up the volume/helper left by a failed attempt and retry.
attempt=0
until hdiutil create -volname "$EDITION_NAME" -srcfolder "$DMG_STAGE" -ov -format UDZO "$DMG_OUT"; do
  attempt=$((attempt + 1))
  if [ "$attempt" -ge 5 ]; then
    echo "hdiutil create failed after $attempt attempts" >&2
    exit 1
  fi
  echo "hdiutil create failed (attempt $attempt); cleaning up and retrying" >&2
  rm -f "$DMG_OUT"
  hdiutil detach "/Volumes/$EDITION_NAME" -force >/dev/null 2>&1 || true
  pkill -9 -f diskimages-helper >/dev/null 2>&1 || true
  sync || true
  sleep 5
done
echo "built $DMG_OUT"
