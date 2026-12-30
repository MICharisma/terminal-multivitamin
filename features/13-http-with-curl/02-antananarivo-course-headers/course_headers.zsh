#!/usr/bin/env zsh
# HTTP with curl · 02 · Antananarivo course material headers
#
# Teaches:
#   - `curl -I` asks for headers only (HEAD), without downloading the body
#   - `curl -sI` does the same quietly so you can branch on Content-Type
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/antananarivo-course.XXXXXX")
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

# region: stage-course
# focus: syllabus.json
mkdir -p www
cp "${0:A:h}/fixtures/syllabus.json" www/syllabus.json
cp "${0:A:h}/fixtures/reading-list.txt" www/reading-list.txt
# endregion: stage-course

coproc python3 "${0:A:h:h}/serve_static.py"
server_pid=$!
read -p -t 5 port || { print -u2 "The local server did not start"; exit 1; }
export no_proxy=127.0.0.1
base="http://127.0.0.1:${port}"

# region: head-probe
# focus: curl -q -I
print "== status lines"
for asset in syllabus.json reading-list.txt; do
  curl -q -I "$base/$asset" 2>/dev/null | awk 'NR == 1 {sub(/\r$/, ""); print "  " $0}'
done
# endregion: head-probe

# region: branch-type
# focus: curl -q -sI
print "== route by content-type"
for asset in syllabus.json reading-list.txt; do
  ctype=$(curl -q -sI "$base/$asset" | tr -d '\r' | awk -F': ' 'tolower($1)=="content-type" {print tolower($2); exit}')
  case $ctype in
    (application/json*) print "  $asset -> parse as json ($ctype)" ;;
    (text/plain*)       print "  $asset -> show as text ($ctype)" ;;
    (*)                 print "  $asset -> unknown ($ctype)" ;;
  esac
done
# endregion: branch-type
