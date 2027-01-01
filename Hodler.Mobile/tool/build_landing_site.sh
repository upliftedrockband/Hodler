#!/usr/bin/env bash
# Builds the static promotion site: the public landing page without the app
# behind it (lib/main_site.dart), ready for any static host.
#
#   tool/build_landing_site.sh [output-dir]
#
# Environment:
#   SITE_URL   Canonical address written into the page head and sitemap
#              (default https://www.hodlerapp.eu/). Must end with "/".
#   BASE_HREF  <base href> of the build (default "/"), for hosting under a
#              sub-path.
#   LATEST_DESKTOP_TAG
#              Latest stable GitHub release tag (e.g. v1.2.5), injected into
#              the desktop download section. Empty falls back to the
#              releases/latest redirect.
#
# The output is plain files: no service worker and no web manifest, because
# the site is a page to read, not an app to install, and an offline cache would
# keep visitors on a stale build after every deploy.
set -euo pipefail

cd "$(dirname "$0")/.."

out="${1:-build/landing-site}"
case "$out" in /*) ;; *) out="$PWD/$out" ;; esac
site_url="${SITE_URL:-https://www.hodlerapp.eu/}"
base_href="${BASE_HREF:-/}"
latest_desktop_tag="${LATEST_DESKTOP_TAG:-}"

[[ "$site_url" == */ ]] || { echo "SITE_URL must end with /" >&2; exit 1; }

rm -rf "$out"
flutter build web --release \
  --target lib/main_site.dart \
  --base-href "$base_href" \
  --dart-define=HODLER_LATEST_DESKTOP_TAG="$latest_desktop_tag" \
  --pwa-strategy none \
  --no-web-resources-cdn \
  --no-wasm-dry-run \
  --output "$out"

index="$out/index.html"

# Drop the app's PWA wiring: the manifest starts the installed app at
# `?app=1`, which this build does not have, and the inline registration would
# install a service worker the site must not have.
perl -0pi -e 's#\s*<link rel="manifest"[^>]*>##' "$index"
perl -0pi -e 's#\s*<script>\s*if \(.serviceWorker. in navigator\).*?</script>##s' "$index"
rm -f "$out/manifest.json" "$out/flutter_service_worker.js" "$out/.last_build_id"

# Canonical address and the remaining Open Graph fields, so shared links and
# search engines point at the public domain rather than a mirror.
og_image="${site_url}icons/Icon-512.png"
perl -0pi -e "s#(<meta property=\"og:type\"[^>]*>)#\$1\n    <meta property=\"og:url\" content=\"${site_url}\">\n    <meta property=\"og:image\" content=\"${og_image}\">\n    <link rel=\"canonical\" href=\"${site_url}\">#" "$index"

grep -q 'rel="canonical"' "$index" || { echo "canonical link was not written" >&2; exit 1; }
if grep -q 'serviceWorker' "$index"; then
  echo "service worker registration is still in index.html" >&2
  exit 1
fi

cat > "$out/robots.txt" <<EOF
User-agent: *
Allow: /

Sitemap: ${site_url}sitemap.xml
EOF

cat > "$out/sitemap.xml" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url><loc>${site_url}</loc></url>
</urlset>
EOF

# Apache (OVHcloud web hosting): the apex redirects to www, HTTPS only, and
# revalidate the entry files on every visit because Flutter's output names are
# not content-hashed.
cat > "$out/.htaccess" <<'EOF'
Options -Indexes
DirectoryIndex index.html
ErrorDocument 404 /index.html

<IfModule mod_rewrite.c>
  RewriteEngine On
  RewriteCond %{HTTP_HOST} ^hodlerapp\.eu$ [NC]
  RewriteRule ^ https://www.hodlerapp.eu%{REQUEST_URI} [L,R=301]
  RewriteCond %{HTTPS} off
  RewriteCond %{HTTP:X-Forwarded-Proto} !https
  RewriteRule ^ https://%{HTTP_HOST}%{REQUEST_URI} [L,R=301]
</IfModule>

<IfModule mod_headers.c>
  Header always set X-Content-Type-Options "nosniff"
  Header always set Referrer-Policy "strict-origin-when-cross-origin"
  Header always set X-Frame-Options "SAMEORIGIN"
  <FilesMatch "^(index\.html|flutter_bootstrap\.js|flutter\.js|main\.dart\.js|version\.json)$">
    Header set Cache-Control "no-cache"
  </FilesMatch>
</IfModule>

<IfModule mod_mime.c>
  AddType application/wasm .wasm
</IfModule>
EOF

echo "Landing site written to $out"
