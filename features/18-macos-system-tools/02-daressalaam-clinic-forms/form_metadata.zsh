#!/usr/bin/env zsh
# requires: macos
# macOS system tools · 02 · Dar es Salaam clinic forms, reading Spotlight metadata
#
# Teaches:
#   - `for form in intake/*.txt` walks every form once
#   - `mdls -name kMDItemFSName -name kMDItemFSSize` prints selected attributes
#   - relative names stay in the ledger; absolute temp paths never do
set -o errexit -o nounset -o pipefail

if [[ $OSTYPE != darwin* ]]; then
  print -u2 "form_metadata.zsh uses mdls, a macOS tool"
  exit 2
fi

workdir=$(mktemp -d "${TMPDIR:-/tmp}/dar-clinic.XXXXXX")
trap 'rm -rf -- "$workdir"' EXIT
cd -- "$workdir"

mkdir -p intake
print "patient: Amina Juma; fever clinic" > intake/amina-juma.txt
print "patient: Baraka Mwinyi; follow-up" > intake/baraka-mwinyi.txt

# region: loop-forms
# focus: for form in intake/*.txt
print "== intake metadata:"
for form in intake/*.txt; do
# endregion: loop-forms
  # region: mdls-names
  # focus: mdls -name kMDItemFSName
  fsname=$(mdls -name kMDItemFSName -raw -- $form)
  # endregion: mdls-names
  # region: size-check
  # focus: [[ $bytes == <-> ]]
  bytes=$(mdls -raw -name kMDItemFSSize -- "$form")
  [[ $bytes == <-> ]] || { print -u2 "missing size for ${form:t}"; exit 1; }
  print "${form:t} fsname=$fsname size=present"
  # endregion: size-check
done
