#!/usr/bin/env zsh
# Homebrew · 11 · Medellín conservatory Brewfile dump
#
# Teaches:
#   - The dump goes to a temporary copy, leaving the original Brewfile intact.
#   - `diff` returns 0 for identical files, 1 for differences and a higher value for an error.
set -o errexit -o nounset -o pipefail

here=${0:A:h}
workdir=$(mktemp -d "${TMPDIR:-/tmp}/eafit-conservatory-brew.XXXXXX")
trap 'rm -rf -- "$workdir"' EXIT
cp -R -- $here/fixtures/. $workdir/
cd -- "$workdir"
PATH=$workdir/bin:$PATH

# region: dump-live
# focus: brew bundle dump
brew bundle dump --file "$workdir/Brewfile.live" --force
print "dumped live Brewfile: $(wc -l < Brewfile.live | tr -d ' ') lines"
# endregion: dump-live

# region: diff-committed
# focus: diff -u --label Brewfile
print "== drift vs committed Brewfile:"
diff_code=0
diff -u --label Brewfile --label Brewfile.live Brewfile Brewfile.live || diff_code=$?
# endregion: diff-committed

# region: drift-status
# focus: case $diff_code in
case $diff_code in
  0) print "(no drift)" ;;
  1) print "(review the changes above)" ;;
  *) exit "$diff_code" ;;
esac
# endregion: drift-status
