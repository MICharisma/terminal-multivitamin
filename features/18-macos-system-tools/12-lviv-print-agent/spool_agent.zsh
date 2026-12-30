#!/usr/bin/env zsh
# requires: macos
# macOS system tools · 12 · Lviv print shop launch agent dry-run
#
# Teaches:
#   - `plutil -create` and `-insert` build the property list one value at a time
#   - `plutil -extract` reads back the label and `-lint` checks the completed file
#   - The script prints the proposed `launchctl print` target without loading an agent
set -o errexit -o nounset -o pipefail

if [[ $OSTYPE != darwin* ]]; then
  print -u2 "spool_agent.zsh uses plutil/launchctl, macOS tools"
  exit 2
fi

workdir=$(mktemp -d "${TMPDIR:-/tmp}/lviv-print.XXXXXX")
trap 'rm -rf -- "$workdir"' EXIT
cd -- "$workdir"

# region: draft-spool
# focus: plutil -create xml1
label=com.micharisma.multivitamin.lviv-spool
plist="$label.plist"
plutil -create xml1 "$plist"
plutil -insert Label -string "$label" "$plist"
# endregion: draft-spool

# region: spool-args
# focus: ProgramArguments.0
plutil -insert ProgramArguments -xml "<array/>" "$plist"
plutil -insert ProgramArguments.0 -string /usr/bin/true "$plist"
[[ $(plutil -extract Label raw "$plist") == "$label" ]]
# endregion: spool-args

# region: lint-spool
# focus: plutil -lint
plutil -lint "$plist" >/dev/null
print "lint: ok"
# endregion: lint-spool

# region: would-print
# focus: launchctl print
print "would: launchctl print gui/\$UID/$label"
print "target label: $label"
# endregion: would-print
