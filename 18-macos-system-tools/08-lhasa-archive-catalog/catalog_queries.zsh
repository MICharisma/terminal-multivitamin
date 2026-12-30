#!/usr/bin/env zsh
# requires: macos
# macOS system tools · 08 · Lhasa archive catalog queries
#
# Teaches:
#   - An associative array pairs each shelf with a query.
#   - `mdfind -onlyin` limits the search to the example’s temporary archive.
#   - Spotlight may skip temporary files. Check the query status independently of its hit count.
set -o errexit -o nounset -o pipefail

if [[ $OSTYPE != darwin* ]]; then
  print -u2 "catalog_queries.zsh uses mdfind, a macOS tool"
  exit 2
fi

workdir=$(mktemp -d "${TMPDIR:-/tmp}/lhasa-archive.XXXXXX")
trap 'rm -rf -- "$workdir"' EXIT
cd -- "$workdir"
print "woodblock" > block.txt
print "shelf 4" > thangka-notes.txt

typeset -A queries
queries=(
  woodblocks 'kMDItemTextContent == "woodblock"c'
  thangka    'kMDItemDisplayName == "*thangka*"c'
)

typeset -A snap
snap=( ${(kv)queries} )

for shelf in ${(ok)snap}; do
  query=$snap[$shelf]
  print "shelf $shelf query: $query"
  if mdfind -onlyin "$workdir" "$query" >/dev/null; then
    print "shelf $shelf mdfind: ok"
  else
    print -u2 "shelf $shelf mdfind: failed"
    exit 1
  fi
done
