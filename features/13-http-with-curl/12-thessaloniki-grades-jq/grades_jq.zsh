#!/usr/bin/env zsh
# HTTP with curl · 12 · Thessaloniki grade roster with jq
#
# Teaches:
#   - `jq -r` prints raw strings without JSON quotes
#   - `jq` filters and projects nested JSON fields
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/thessaloniki-grades.XXXXXX")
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

mkdir -p www
cp "${0:A:h}/fixtures/roster.json" www/roster.json

coproc python3 "${0:A:h:h}/serve_static.py"
server_pid=$!
read -p -t 5 port || { print -u2 "The local server did not start"; exit 1; }
export no_proxy=127.0.0.1
base="http://127.0.0.1:${port}"

# region: roster
# focus: -o roster.json
curl -q -fsS -o roster.json "$base/roster.json"
# endregion: roster

# region: list-names
# focus: jq -r
print "== choir roll"
jq -r '.students[].name' roster.json | while IFS= read -r name; do
  print "  $name"
done
# endregion: list-names

# region: filter-passing
# focus: select(.grade >= 15)
print "== passing (grade >= 15)"
jq -r '.students[] | select(.grade >= 15) | "\(.name)=\(.grade)"' roster.json | while IFS= read -r row; do
  print "  $row"
done
# endregion: filter-passing
