#!/usr/bin/env bash
# Checks scripts/update.sh without the network: it writes the manifest from
# a saved checksums.txt, and refuses input it cannot use.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }

export CHECKSUMS="$root/scripts/testdata/checksums.txt"
export OUT="$tmp/modelctl.json"

# A leading v is accepted; the result is JSON with each platform's own
# archive, checksum and folder.
"$root/scripts/update.sh" v0.5.0 > /dev/null
"${PYTHON:-python3}" - "$OUT" "$CHECKSUMS" <<'PY' || fail "the manifest is not what was expected"
import json, sys
manifest = json.load(open(sys.argv[1], encoding="utf-8"))
sums = dict(reversed(line.split()) for line in open(sys.argv[2], encoding="utf-8") if line.strip())
assert manifest["version"] == "0.5.0", manifest["version"]
assert manifest["bin"] == "modelctl.exe"
for arch, name in (("64bit", "windows_amd64"), ("arm64", "windows_arm64")):
    entry = manifest["architecture"][arch]
    archive = "modelctl_0.5.0_%s.zip" % name
    assert entry["url"].endswith("/v0.5.0/" + archive), entry["url"]
    assert entry["hash"] == sums[archive], arch
    assert entry["extract_dir"] == "modelctl_0.5.0_" + name, entry["extract_dir"]
    auto = manifest["autoupdate"]["architecture"][arch]
    assert auto["url"].endswith("/v$version/modelctl_$version_%s.zip" % name), auto["url"]
assert manifest["autoupdate"]["hash"]["url"] == "$baseurl/checksums.txt"
PY

# A version the checksums file does not cover writes nothing and fails.
rm -f "$OUT"
if "$root/scripts/update.sh" 9.9.9 > /dev/null 2>&1; then fail "accepted a version with no checksums"; fi
[ ! -e "$OUT" ] || fail "wrote a manifest for a version with no checksums"

# Something that is not a version is refused.
if "$root/scripts/update.sh" 'latest' > /dev/null 2>&1; then fail "accepted a version that is not one"; fi

# The committed manifest is what the script writes for its own version.
committed="$(sed -n 's/^    "version": "\(.*\)",$/\1/p' "$root/bucket/modelctl.json")"
if [ "$committed" = "0.5.0" ]; then
  "$root/scripts/update.sh" 0.5.0 > /dev/null
  diff -u "$root/bucket/modelctl.json" "$OUT" || fail "bucket/modelctl.json was edited by hand, or the script changed without being run"
fi

echo "ok"
