#!/usr/bin/env zsh
# requires: macos
# macOS system tools · 11 · Cebu school handout metadata
#
# Teaches:
#   - `exec {list}< <(...)` opens a file descriptor for the generated list.
#   - `mdls -raw` prints the value of a single attribute.
#   - `exec {list}<&-` closes the descriptor once the list is exhausted.
set -o errexit -o nounset -o pipefail

if [[ $OSTYPE != darwin* ]]; then
  print -u2 "handout_names.zsh uses mdls, a macOS tool"
  exit 2
fi

workdir=$(mktemp -d "${TMPDIR:-/tmp}/cebu-handouts.XXXXXX")
trap 'rm -rf -- "$workdir"' EXIT
cd -- "$workdir"

mkdir -p handouts
print "volcanoes of the Visayas" > handouts/visayas-volcanoes.txt
print "coral survey worksheet" > handouts/coral-worksheet.txt

# region: process-list
# focus: <(
print "== handout FS names:"
exec {list}< <(print -rl -- handouts/*.txt)
# endregion: process-list

# region: handout-check
# focus: while IFS= read -r

while IFS= read -r handout; do
# endregion: handout-check
  # region: mdls-raw
  # focus: mdls -raw
  name=$(mdls -raw -name kMDItemFSName -- "$handout")
  [[ $name == "${handout:t}" ]] || { print -u2 "unexpected name for $handout"; exit 1; }
  print -r -- "$name"
done <&$list
exec {list}<&-
  # endregion: mdls-raw
