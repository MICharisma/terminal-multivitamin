#!/usr/bin/env zsh
# requires: macos
# macOS desktop bridges · 08 · Valletta maritime museum wall-label captures
#
# Teaches:
#   - An array keeps each label next to its output path.
#   - The plan builds a quiet capture command with `-x` and omits window shadows with `-o`.
#   - Both terminal modes print the plan. Neither mode takes a screenshot.
set -o errexit -o nounset -o pipefail

if [[ $OSTYPE != darwin* ]]; then
  print -u2 "label_captures.zsh uses screencapture, a macOS tool"
  exit 2
fi

workdir=$(mktemp -d "${TMPDIR:-/tmp}/valletta-labels.XXXXXX")
trap 'rm -rf -- "$workdir"' EXIT
cd -- "$workdir"

mkdir -p shots
typeset -a plan
plan=(
  "gallery-a:shots/gallery-a-label.png"
  "gallery-b:shots/gallery-b-label.png"
)

headless=0
[[ $TERM == dumb || ! -t 1 ]] && headless=1

# This lesson never captures a screen.
for spec in $plan; do
  label=${spec%%:*}
  dest=${spec#*:}
  cmd=(screencapture -x -o -- $dest)
  if (( headless )); then
    print -r -- "would: ${(j: :)cmd}  # $label"
  else
    print -r -- "interactive capture skipped in catalog, use: ${(j: :)cmd}"
  fi
  print "planned: $label"
done
