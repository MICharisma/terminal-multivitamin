#!/usr/bin/env zsh
# HTTP with curl · 09 · Stuttgart parts catalog download
#
# Teaches:
#   - `curl -O` writes the body to a file named after the remote path's final
#     segment (bearing-6204.txt, seal-nitrile.txt)
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/stuttgart-parts.XXXXXX")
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

mkdir -p www/catalog
cp "${0:A:h}/fixtures/bearing-6204.txt" www/catalog/bearing-6204.txt
cp "${0:A:h}/fixtures/seal-nitrile.txt" www/catalog/seal-nitrile.txt

coproc python3 "${0:A:h:h}/serve_static.py"
server_pid=$!
read -p -t 5 port || { print -u2 "The local server did not start"; exit 1; }
export no_proxy=127.0.0.1
base="http://127.0.0.1:${port}"
# region: parts-list
# focus: parts=
parts=(bearing-6204.txt seal-nitrile.txt)
# endregion: parts-list

# region: remote-name
# focus: curl -q -fsS -O
print "== catalog downloads"
() {
  emulate -L zsh
  local part
  for part in "$@"; do
    curl -q -fsS -O "$base/catalog/$part"
    print "  saved ${part:t}"
  done
} $parts
# endregion: remote-name

# region: list-saved
# focus: ls
print "== workdir sheets"
ls -1 *.txt | while IFS= read -r sheet; do
  print "  $sheet"
done
# endregion: list-saved
