#!/usr/bin/env zsh
# HTTP with curl · 01 · Valparaíso Saturday ferry timetable
#
# Teaches:
#   - `curl -o` writes the response body to a named file instead of stdout
#   - `curl -sS` stays quiet on progress but still shows errors
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/valparaiso-ferry.XXXXXX")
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
cp "${0:A:h}/fixtures/saturday.txt" www/saturday.txt

# region: read-port
# focus: read -p
coproc python3 "${0:A:h:h}/serve_static.py"
server_pid=$!
read -p -t 5 port || { print -u2 "The local server did not start"; exit 1; }
export no_proxy=127.0.0.1
base="http://127.0.0.1:${port}"
# endregion: read-port

# region: save-timetable
# focus: -o ferry-saturday.txt
curl -q -fsS -o ferry-saturday.txt "$base/saturday.txt"
print "== saved"
print "  ferry-saturday.txt"
# endregion: save-timetable

# region: show-body
# focus: head -n 2
print "== first crossings"
head -n 2 ferry-saturday.txt | while IFS= read -r line; do
  print "  $line"
done
# endregion: show-body
