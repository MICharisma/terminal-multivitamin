#!/usr/bin/env zsh
# Processes and jobs · 04 · Chiang Mai temple school, signalling the lantern crew
#
# Teaches:
#   - `pgrep -f pattern` finds process ids by matching the full command line
#   - `pgrep -P $ppid` finds children of one parent; combine with `-f` for a shortlist
#   - `pkill -TERM -P $$ -f pattern` sends a signal by the same match; it returns 1 when nobody matched
#   - prefer matching a unique marker in the command (`lantern-crew:gate`) over a bare `sleep`
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/wat-chedi-luang.XXXXXX")
typeset -a workers=()
cleanup() {
  local pid
  for pid in $workers; kill -TERM $pid 2>/dev/null || true
  wait 2>/dev/null || true
  rm -rf -- "$workdir"
}
trap cleanup EXIT
cd -- "$workdir"

crew_name() {
  ps -o command= -p $1 | awk '{ print $1 }'
}

# region: start-crew
# focus: exec -a
start_crew() {
  local post=$1
  ( exec -a "lantern-crew:$post" zsh -c '
      trap "exit 0" TERM
      : > "$1.ready"
      while true; do sleep 0.1; done
    ' zsh "$post" ) &
  workers+=( $! )
}

start_crew gate
start_crew river
start_crew roof
until [[ -e gate.ready && -e river.ready && -e roof.ready ]]; do
  (( SECONDS < 5 )) || { print -u2 "workers did not start"; exit 1; }
  sleep 0.02
done
print "crew started: $#workers lantern posts"
# endregion: start-crew

# region: pgrep-children
# focus: pgrep -P $$ -f 'lantern-crew:'
print "== our lantern crew (children of this script):"
pgrep -P $$ -f 'lantern-crew:' | while read -r pid; do
  print "  $(crew_name $pid)"
done | sort
# endregion: pgrep-children

# region: pgrep-one
# focus: pgrep -P $$ -f 'lantern-crew:river'
river_pid=$(pgrep -P $$ -f 'lantern-crew:river')
print "== river post only: $(crew_name $river_pid)"
# endregion: pgrep-one

# region: pkill-one
# focus: pkill -TERM -P $$ -f 'lantern-crew:river'
pkill -TERM -P $$ -f 'lantern-crew:river'
wait $river_pid
workers=( ${workers:#$river_pid} )
print "== after pkill on river:"
pgrep -P $$ -f 'lantern-crew:' | while read -r pid; do
  print "  still up: $(crew_name $pid)"
done | sort
# endregion: pkill-one

# region: pkill-rest
# focus: pkill -TERM -P $$ -f 'lantern-crew:'
pkill -TERM -P $$ -f 'lantern-crew:'
wait $workers
workers=()
if pgrep -P $$ -f 'lantern-crew:' >/dev/null; then
  print "== cleanup failed"
else
  print "== yard clear: pkill returned and nobody matches"
fi
# endregion: pkill-rest
