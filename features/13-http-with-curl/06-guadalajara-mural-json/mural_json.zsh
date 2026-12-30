#!/usr/bin/env zsh
# HTTP with curl · 06 · Guadalajara mural JSON submission
#
# Teaches:
#   - `jq -n` builds JSON with quoted text and a numeric panel count
#   - `curl --json` posts the record with JSON request and response headers
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/guadalajara-mural.XXXXXX")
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

coproc python3 "${0:A:h}/fixtures/echo_json.py"
server_pid=$!
read -p -t 5 port || { print -u2 "The local server did not start"; exit 1; }
export no_proxy=127.0.0.1
base="http://127.0.0.1:${port}"

# region: mural-draft
# focus: typeset -A
typeset -A mural
mural=(
  title    "alegria del barrio"
  district "tlaquepaque"
  panels   "12"
)
# endregion: mural-draft

print "== mural registry"
# region: mural-json
# focus: --argjson
payload=$(jq -n \
  --arg title "$mural[title]" \
  --arg district "$mural[district]" \
  --argjson panels "$mural[panels]" \
  '{title: $title, district: $district, panels: $panels}')
# endregion: mural-json

# region: json-post
# focus: --json
reply=$(curl -q -fsS --json "$payload" "$base/murals")
print -r -- "  $reply"
# endregion: json-post
