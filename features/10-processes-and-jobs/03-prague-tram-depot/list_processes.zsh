#!/usr/bin/env zsh
# Processes and jobs · 03 · Prague tram depot, reading the night shift's process list
#
# Teaches:
#   - `exec -a` names each tram process for the duration of this exercise
#   - `ps -o` selects columns and `ps -p` restricts the report to one or more known PIDs
#   - `S` identifies a sleeping job and `T` a stopped one. Wait for the requested state before printing the row.
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/dpp-vozovna.XXXXXX")
typeset -a workers=()
cleanup() {
  local pid
  for pid in $workers; do
    kill -CONT $pid 2>/dev/null || true
    kill -TERM $pid 2>/dev/null || true
  done
  wait 2>/dev/null || true
  rm -rf -- "$workdir"
}
trap cleanup EXIT
cd -- "$workdir"

# region: start-trams
# focus: exec -a "$tram"
for tram in tram-15-androva tram-22-palmovka; do
  (exec -a "$tram" sleep 30) &
  workers+=( $! )
done
# endregion: start-trams

# region: observe-state
# focus: ps -o state=
wait_for_state() {
  local pid=$1 target=$2
  repeat 100; do
    [[ $(ps -o state= -p "$pid") == $target* ]] && return 0
    sleep 0.02
  done
  print -u2 "tram $pid did not reach state $target"
  return 1
}
for pid in $workers; do wait_for_state "$pid" S; done
# endregion: observe-state

# region: columns
# focus: ps -o state=,command=
show_trams() {
  ps -o state=,command= -p "$1" |
    awk '{printf "  state=%s cmd=%s\n", substr($1, 1, 1), $2}' |
    sort -k2,2
}
print "== night shift, our own columns:"
show_trams ${(j:,:)workers}
# endregion: columns

# region: one-process
# focus: show_trams $workers[1]
print "== just tram 15:"
show_trams $workers[1]
# endregion: one-process

# region: stop-state
# focus: kill -STOP $workers[2]
kill -STOP $workers[2]
wait_for_state $workers[2] T
print "== after STOP on tram 22:"
show_trams ${(j:,:)workers}
kill -CONT $workers[2]
# endregion: stop-state

# region: no-grep-self
# focus: ps -o pid= -p ${(j:,:)workers}
print "== matching by pid list, not by grep:"
count=$(ps -o pid= -p ${(j:,:)workers} | awk 'END {print NR}')
print "  tracked $count of our own trams"
# endregion: no-grep-self
