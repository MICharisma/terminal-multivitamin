#!/usr/bin/env zsh
# HTTP with curl · 13 · Hobart release manifest
#
# Teaches:
#   - combine `curl -fsSL`, `curl -H`, `curl -w`, and `jq` on one release pull
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/hobart-release.XXXXXX")
server_pid=
cleanup() {
  if [[ -n $server_pid ]]; then
    kill "$server_pid" 2>/dev/null || true
    wait "$server_pid" 2>/dev/null || true
  fi
  rm -rf -- "$workdir"
}
trap cleanup EXIT
cd -- "$workdir"

mkdir -p www/releases
cp "${0:A:h}/fixtures/manifest.json" www/releases/manifest.json

coproc python3 "${0:A:h:h}/serve_static.py"
server_pid=$!
read -p -t 5 port || { print -u2 "The local server did not start"; exit 1; }
export no_proxy=127.0.0.1
base="http://127.0.0.1:${port}"
# region: release-headers
# focus: -H "Authorization:
token="harbour-desk-2026"
headers=(-H "Authorization: Bearer $token" -H "Accept: application/json")
# endregion: release-headers

# region: fetch-manifest
# focus: curl -q -fsSL
fetch_manifest() {
  local url=$1 out=$2
  curl -q -fsSL "$headers[@]" -o "$out" -w '%{http_code}' "$url"
}
# endregion: fetch-manifest

# region: write-status
# focus: code=$(fetch_manifest
print "== release pull"
code=$(fetch_manifest "$base/releases/manifest.json" manifest.json)
print "  http_code=$code"
# endregion: write-status

# region: active-channels
# focus: jq -r
print "== active channels"
jq -r '.channels[] | select(.active) | "\(.name)=\(.version)"' manifest.json | while IFS= read -r row; do
  print "  $row"
done
# endregion: active-channels
