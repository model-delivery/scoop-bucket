#!/usr/bin/env bash
# Writes bucket/modelctl.json for one released version of the registry.
#
#   scripts/update.sh 0.5.0
#
# The checksums come from the release's own checksums.txt. Set CHECKSUMS to
# a local copy of that file to run without the network (the test does), and
# OUT to write somewhere other than bucket/modelctl.json.
set -euo pipefail

version="${1:?usage: scripts/update.sh <version, such as 0.5.0>}"
version="${version#v}"
case "$version" in
  *[!0-9.]* | "") echo "not a release version: $version" >&2; exit 2 ;;
esac

root="$(cd "$(dirname "$0")/.." && pwd)"
out="${OUT:-$root/bucket/modelctl.json}"
releases="https://github.com/model-delivery/registry/releases/download"
base="$releases/v${version}"

sums="${CHECKSUMS:-}"
if [ -z "$sums" ]; then
  sums="$(mktemp)"
  trap 'rm -f "$sums"' EXIT
  curl -fsSL --retry 3 "$base/checksums.txt" -o "$sums"
fi

# The checksum of one platform's archive, or a failure naming it.
sum() {
  local file="modelctl_${version}_$1.zip" found
  found="$(awk -v f="$file" '$2 == f { print $1 }' "$sums")"
  if ! printf '%s' "$found" | grep -Eq '^[0-9a-f]{64}$'; then
    echo "checksums.txt has no SHA-256 for $file" >&2
    exit 1
  fi
  printf '%s' "$found"
}

amd64="$(sum windows_amd64)"
arm64="$(sum windows_arm64)"

# \$version and \$baseurl below are Scoop's own placeholders, for its
# checkver and autoupdate tools; they are written out as they stand.
cat > "$out" <<EOF2
{
    "version": "${version}",
    "description": "Self-hosted registry and Hugging Face mirror for AI models and datasets",
    "homepage": "https://model.delivery",
    "license": "Apache-2.0",
    "architecture": {
        "64bit": {
            "url": "${base}/modelctl_${version}_windows_amd64.zip",
            "hash": "${amd64}",
            "extract_dir": "modelctl_${version}_windows_amd64"
        },
        "arm64": {
            "url": "${base}/modelctl_${version}_windows_arm64.zip",
            "hash": "${arm64}",
            "extract_dir": "modelctl_${version}_windows_arm64"
        }
    },
    "bin": "modelctl.exe",
    "notes": "Start the registry with: modelctl serve   (it prints an admin token on first start)",
    "checkver": {
        "github": "https://github.com/model-delivery/registry"
    },
    "autoupdate": {
        "architecture": {
            "64bit": {
                "url": "${releases}/v\$version/modelctl_\$version_windows_amd64.zip",
                "extract_dir": "modelctl_\$version_windows_amd64"
            },
            "arm64": {
                "url": "${releases}/v\$version/modelctl_\$version_windows_arm64.zip",
                "extract_dir": "modelctl_\$version_windows_arm64"
            }
        },
        "hash": {
            "url": "\$baseurl/checksums.txt"
        }
    }
}
EOF2

echo "wrote $out for version $version"
