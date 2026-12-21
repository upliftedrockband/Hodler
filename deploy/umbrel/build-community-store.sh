#!/usr/bin/env bash
# Build the Umbrel community app store from deploy/umbrel/hodler.
#
#   deploy/umbrel/build-community-store.sh <output-dir> [store-id]
#
# Umbrel's official store (getumbrel/umbrel-apps) takes deploy/umbrel/hodler as is.
# A community store prefixes every app id with the store id, so the package is
# rewritten: id `hodler` -> `<store-id>-hodler`, container names
# `hodler_<service>_1` -> `<store-id>-hodler_<service>_1`, exports
# `APP_HODLER_*` -> `APP_<STORE_ID>_HODLER_*`. Community stores also host their own
# icon and gallery, so those point at the files committed under deploy/assets.
#
# Push <output-dir> as the root of a public git repository and add its URL in
# umbrelOS: App Store -> (...) -> Community App Stores.
set -euo pipefail

out="${1:?usage: build-community-store.sh <output-dir> [store-id]}"
store_id="${2:-upliftedrockband}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
app_id="${store_id}-hodler"
export_prefix="APP_$(tr '[:lower:]-' '[:upper:]_' <<<"${app_id}")"
assets="https://raw.githubusercontent.com/upliftedrockband/Hodler/main/deploy/assets"

mkdir -p "${out}"
rm -rf "${out:?}/${app_id}"
cp -r "${here}/hodler" "${out}/${app_id}"

cat > "${out}/umbrel-app-store.yml" <<EOF
id: "${store_id}"
name: "Hodler"
EOF

manifest="${out}/${app_id}/umbrel-app.yml"
compose="${out}/${app_id}/docker-compose.yml"
exports="${out}/${app_id}/exports.sh"

sed -i "s/^id: hodler$/id: ${app_id}/" "${manifest}"
sed -i "s#^gallery: \[\]#icon: ${assets}/icon.svg\ngallery:\n  - ${assets}/gallery/1.jpg\n  - ${assets}/gallery/2.jpg\n  - ${assets}/gallery/3.jpg#" "${manifest}"
sed -i "s/hodler_\([a-z]*\)_1/${app_id}_\1_1/g" "${compose}"
sed -i "s/APP_HODLER_/${export_prefix}_/g" "${compose}" "${exports}"

cat > "${out}/README.md" <<EOF
# Hodler – Umbrel community app store

Add this repository's URL in umbrelOS under **App Store → ⋯ → Community App Stores**, then
install **Hodler**. Generated from
[deploy/umbrel](https://github.com/upliftedrockband/Hodler/tree/main/deploy/umbrel) in the
Hodler repository; change the package there, not here.
EOF

echo "Community store written to ${out} (app id ${app_id})"
