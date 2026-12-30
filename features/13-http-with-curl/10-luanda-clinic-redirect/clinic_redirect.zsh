#!/usr/bin/env zsh
# HTTP with curl · 10 · Luanda clinic redirect chain
#
# Teaches:
#   - `curl -L` follows Location redirects (here a 302 from /clinic to intake)
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/luanda-clinic.XXXXXX")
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

coproc python3 "${0:A:h}/fixtures/redirect_server.py"
server_pid=$!
read -p -t 5 port || { print -u2 "The local server did not start"; exit 1; }
export no_proxy=127.0.0.1
base="http://127.0.0.1:${port}"

# region: without-follow
# focus: curl -q -sS -o
print "== without following redirects"
code=$(curl -q -sS -o /dev/null -w '%{http_code}' "$base/clinic")
print "  http_code=$code"
# endregion: without-follow

print "== with curl -L"
# region: follow-redirect
# focus: -L
curl -q -fsS -L --max-redirs 1 -o intake.txt "$base/clinic"
# endregion: follow-redirect

# region: intake
# focus: read -r
while IFS= read -r record; do
  print -r -- "  $record"
done < intake.txt
# endregion: intake
