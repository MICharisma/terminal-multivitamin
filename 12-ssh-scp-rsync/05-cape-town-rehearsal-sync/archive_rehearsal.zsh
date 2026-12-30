#!/usr/bin/env zsh
# ssh, scp, and rsync · 05 · Cape Town Baxter Theatre rehearsal sync
#
# Teaches:
#   - `rsync -av` mirrors a folder tree while keeping permissions and times
#   - a trailing slash on the source copies the *contents* into the destination
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/baxter-rehearsal.XXXXXX")
trap 'rm -rf -- "$workdir"' EXIT
cd -- "$workdir"

cp -R -- ${0:A:h}/fixtures/rehearsal .
mkdir -p archive/week-47

print "== rehearsal takes:"
ls -1 rehearsal/act-1

summary=$(rsync -av rehearsal/act-1/ archive/week-47/ | awk '
  /^(sent |sending |Transfer starting:)/ { next }
  /^total size/ { next }
  NF { print }
')
print "== rsync:"
print -r -- "$summary"

print "== archive/week-47:"
ls -1 archive/week-47
