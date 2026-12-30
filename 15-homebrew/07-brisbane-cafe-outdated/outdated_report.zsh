#!/usr/bin/env zsh
# Homebrew · 07 · Brisbane cafe POS outdated report
#
# Teaches:
#   - `brew outdated --json=v2` puts formulae and casks in separate arrays.
#   - `emulate -L zsh` keeps the function’s shell options local.
#   - The checklist compares the first installed version with the available version.
set -o errexit -o nounset -o pipefail

here=${0:A:h}
workdir=$(mktemp -d "${TMPDIR:-/tmp}/paddo-cafe-brew.XXXXXX")
trap 'rm -rf -- "$workdir"' EXIT
cp -R -- $here/fixtures/. $workdir/
cd -- "$workdir"
PATH=$workdir/bin:$PATH

report_outdated() {
  emulate -L zsh
  setopt err_return pipe_fail

  brew outdated --json=v2 | python3 -c '
import json, sys
rows = json.load(sys.stdin)["formulae"]
if not rows:
    print("all formulae current")
for row in rows:
    print("{name}: {installed_versions[0]} -> {current_version}".format(**row))
'
}

print "== Monday opening checklist:"
report_outdated
