#!/usr/bin/env zsh
# Homebrew · 08 · Bucharest museum digitization doctor
#
# Teaches:
#   - A warning can arrive on standard error with a nonzero exit code.
#   - `grep -Ei` matches the two kinds of warning in the sample log.
#   - A clean check, a warning and an unrecognized failure get different reports.
set -o errexit -o nounset -o pipefail

here=${0:A:h}
workdir=$(mktemp -d "${TMPDIR:-/tmp}/mnir-digitize-brew.XXXXXX")
trap 'rm -rf -- "$workdir"' EXIT
cp -R -- $here/fixtures/. $workdir/
cd -- "$workdir"
PATH=$workdir/bin:$PATH

# region: run-doctor
# focus: brew doctor > doctor.log 2>&1
doctor_code=0
brew doctor > doctor.log 2>&1 || doctor_code=$?
print "doctor exit code: $doctor_code"
# endregion: run-doctor

# region: filter-warnings
# focus: grep -Ei
print "== warnings the digitization desk will raise at standup:"
if grep -Ei '^(Warning:|Unexpected )' doctor.log > warnings.txt; then
  # endregion: filter-warnings
  # region: display-warnings
  # focus: ${warning#Warning: }
  while IFS= read -r warning; do
    print -r -- "  ${warning#Warning: }"
  done < warnings.txt
else
  (( $? == 1 )) || exit 2
  if (( doctor_code )); then
    cat doctor.log >&2
    exit "$doctor_code"
  fi
  print "  (none)"
fi
# endregion: display-warnings
