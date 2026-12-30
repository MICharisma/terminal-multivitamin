#!/usr/bin/env zsh
# requires: macos
# Quoting and parameter expansion · 12 · Brisbane jazz club, announcing the next set
#
# Teaches:
#   - `${(q)line}` quotes a value so a generated script can type it back safely
#   - `${(qq)line}` always wraps in single quotes; use it when the result will be re-parsed
#   - a double-quoted AppleScript `-e "say \"$line\""` breaks when `$line` holds `"Bird"`;
#     escaping the embedded quotes fixes it
#   - `say -o file.aiff` writes audio without speaking aloud; `say` is macOS-only
set -o errexit -o nounset -o pipefail

if [[ $OSTYPE != darwin* ]]; then
  print -u2 "announce_set.zsh uses say and osascript, which are macOS tools"
  exit 2
fi

workdir=$(mktemp -d "${TMPDIR:-/tmp}/jazz-club-fortitude.XXXXXX")
trap 'rm -rf -- "$workdir"' EXIT
cd -- "$workdir"

sets=(
  "Maeve O'Connor Quartet: Blue in Green"
  "The Fortitude Five: Take the A Train"
  'Linh "Bird" Nguyen Trio: Autumn Leaves'
)

print '#!/bin/zsh' > render.zsh
for i in {1..$#sets}; do
  line=$sets[i]
  outfile=set-$i.aiff
  print -r -- "say -o ${(q)outfile} -- ${(q)line}" >> render.zsh
done
print "== render.zsh, with (q) so a re-run parses each title as one word:"
sed 's/^/  /' render.zsh

print "same title with (qq), always single-quoted: ${(qq)sets[3]}"

line=$sets[3]
if ! osascript -e "say \"$line\"" 2>/dev/null; then
  print "AppleScript with raw double quotes: broke on \"Bird\""
fi

escaped=${line//\\/\\\\}
escaped=${escaped//\"/\\\"}
osascript -e "say \"$escaped\" saving to POSIX file \"$workdir/announcement.aiff\"" > /dev/null
print "AppleScript with escaped quotes: recorded $line"

zsh render.zsh
aiffs=( set-*.aiff(N.on) )
print "aiff files ready for the interval playlist: ${#aiffs} (${(j:, :)aiffs})"
