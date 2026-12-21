#!/usr/bin/env bash
# Pin every app-store manifest to one released image.
#
#   deploy/pin-image.sh 1.2.0
#
# Resolves the multi-arch index digest of ghcr.io/upliftedrockband/hodler:<version>
# anonymously from GHCR and rewrites every reference under deploy/ and in
# stacker.yml to `ghcr.io/upliftedrockband/hodler:<version>@sha256:<digest>`
# (Umbrel and most stores require the digest of the index, not of one platform).
# The release workflow prints the same digest in its job summary and attaches it
# to the GitHub release as hodler-v<version>.digest.
set -euo pipefail

version="${1:?usage: deploy/pin-image.sh <version, e.g. 1.2.0>}"
version="${version#v}"
repository="upliftedrockband/hodler"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

token="$(curl -fsS "https://ghcr.io/token?scope=repository:${repository}:pull" \
  | python3 -c 'import json, sys; print(json.load(sys.stdin)["token"])')"

digest="$(curl -fsSI \
  -H "Authorization: Bearer ${token}" \
  -H "Accept: application/vnd.oci.image.index.v1+json" \
  -H "Accept: application/vnd.docker.distribution.manifest.list.v2+json" \
  "https://ghcr.io/v2/${repository}/manifests/${version}" \
  | tr -d '\r' | awk 'tolower($1) == "docker-content-digest:" { print $2 }')"

if [[ ! "${digest}" =~ ^sha256:[0-9a-f]{64}$ ]]; then
  echo "Could not resolve ghcr.io/${repository}:${version}; is the release published?" >&2
  exit 1
fi

# The index must list both architectures the packages promise.
manifest="$(curl -fsS \
  -H "Authorization: Bearer ${token}" \
  -H "Accept: application/vnd.oci.image.index.v1+json" \
  -H "Accept: application/vnd.docker.distribution.manifest.list.v2+json" \
  "https://ghcr.io/v2/${repository}/manifests/${digest}")"
for arch in amd64 arm64; do
  if ! grep -q "\"architecture\": *\"${arch}\"" <<<"${manifest}"; then
    echo "ghcr.io/${repository}:${version} has no linux/${arch} image; refusing to pin it." >&2
    exit 1
  fi
done

pinned="ghcr.io/${repository}:${version}@${digest}"
# Only references that already name a concrete version are rewritten; templates that
# take the version from a variable (CapRover) or document a placeholder are left alone.
reference="ghcr\.io/${repository}:[0-9]+\.[0-9]+\.[0-9]+(@sha256:[0-9a-f]{64})?"
mapfile -t files < <(
  grep -rlE "${reference}" "${root}/deploy" "${root}/stacker.yml" 2>/dev/null \
    | grep -v '/pin-image\.sh$' || true
)

for file in "${files[@]}"; do
  sed -E -i "s#${reference}#${pinned}#g" "${file}"
  echo "pinned ${file#"${root}/"}"
done

# Manifests that carry the app version as plain text next to the image.
for file in "${root}/deploy/dokploy/hodler/meta.json" "${root}/deploy/runtipi/apps/hodler/config.json"; do
  [[ -f "${file}" ]] && sed -E -i "s#\"version\": \"[0-9]+\.[0-9]+\.[0-9]+\"#\"version\": \"${version}\"#" "${file}"
done
sed -E -i "s#^  version: \"[0-9]+\.[0-9]+\.[0-9]+\"#  version: \"${version}\"#" \
  "${root}/deploy/casaos/Hodler/docker-compose.yml" 2>/dev/null || true
sed -E -i "s#defaultValue: '[0-9]+\.[0-9]+\.[0-9]+'#defaultValue: '${version}'#" \
  "${root}/deploy/caprover/public/v5/apps/hodler.yml" 2>/dev/null || true

# Manifests that carry the app version separately.
sed -E -i "s#^version: \"[0-9]+\.[0-9]+\.[0-9]+\"#version: \"${version}\"#" \
  "${root}/deploy/umbrel/hodler/umbrel-app.yml" 2>/dev/null || true

echo "${pinned}"
