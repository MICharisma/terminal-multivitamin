#!/usr/bin/env zsh
# requires: macos
# macOS desktop bridges · 11 · Cluj-Napoca deploy notes on the pasteboard
#
# Teaches:
#   - `print -l` writes one service name per line
#   - `pbcopy < <(release_notes)` reads the summary without a temporary notes file
#   - `pbpaste` displays what the next paste will contain
set -o errexit -o nounset -o pipefail

if [[ $OSTYPE != darwin* ]]; then
  print -u2 "deploy_notes.zsh uses pbcopy/pbpaste, macOS pasteboard tools"
  exit 2
fi

workdir=$(mktemp -d "${TMPDIR:-/tmp}/cluj-deploy.XXXXXX")
trap 'rm -rf -- "$workdir"' EXIT
cd -- "$workdir"

release=2026.11.26-transilvania
services=( api-gateway billing-worker )

# region: render-notes
# focus: print -l -- $services
release_notes() {
  print "release: $release"
  print "services:"
  print -l -- $services
  print "migrate: yes"
}
# endregion: render-notes

# region: copy-notes
# focus: pbcopy < <(release_notes)
pbcopy < <(release_notes)
print "deploy notes copied with pbcopy"
# endregion: copy-notes

# region: confirm-paste
# focus: pbpaste
print "== pasteboard:"
pbpaste
# endregion: confirm-paste
