#!/usr/bin/env zsh
# HTTP with curl · 03 · Penang family laksa recipe
#
# Teaches:
#   - `curl -fsSL` fails loud on HTTP errors (`-f`), stays silent (`-s`), shows
#     curl errors (`-S`), and follows redirects (`-L`)
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/penang-laksa.XXXXXX")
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

# region: kitchen
# focus: laksa-nyonya.txt
mkdir -p www/recipes
cp "${0:A:h}/fixtures/laksa-nyonya.txt" www/recipes/laksa-nyonya.txt
# endregion: kitchen

coproc python3 "${0:A:h:h}/serve_static.py"
server_pid=$!
read -p -t 5 port || { print -u2 "The local server did not start"; exit 1; }
export no_proxy=127.0.0.1
base="http://127.0.0.1:${port}"

# region: fail-missing
# focus: curl -q -fsSL
print "== before auntie posts the recipe"
if curl -q -fsSL "$base/recipes/missing-card.txt" -o /dev/null 2>/dev/null; then
  print -u2 "The missing card unexpectedly returned a recipe"
  exit 1
else
  failure=$?
  (( failure == 22 )) || exit "$failure"
  print "  missing card: curl -fsSL failed as expected"
fi
# endregion: fail-missing

# region: fetch-recipe
# focus: curl -q -fsSL
print "== after the laksa card lands"
curl -q -fsSL "$base/recipes/laksa-nyonya.txt" | while IFS= read -r line; do
  print "  $line"
done
# endregion: fetch-recipe
