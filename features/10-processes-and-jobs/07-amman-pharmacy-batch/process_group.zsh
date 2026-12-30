#!/usr/bin/env zsh
# Processes and jobs · 07 · Amman pharmacy, stopping a whole labelling batch with one signal
#
# Teaches:
#   - a process group is a set of processes that share a pgid; `kill -- -$pgid` signals them all
#   - `perl -MPOSIX -e 'POSIX::setsid()...'` starts a new session (and group) portably on macOS and Linux
#   - children started inside that session inherit the group; one TERM reaches every label printer
#   - `ps -o pgid=` reads the group id; compare it with the leader to confirm they match
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/pharmacy-jabal.XXXXXX")
typeset -a workers=()
cleanup() {
  local pid
  for pid in $workers; kill -TERM -- -$pid 2>/dev/null || true
  for pid in $workers; kill -TERM $pid 2>/dev/null || true
  wait 2>/dev/null || true
  rm -rf -- "$workdir"
}
trap cleanup EXIT
cd -- "$workdir"

print -r -- '#!/usr/bin/env zsh
trap "print stopped > $2; exit 0" TERM
print "label printer $1 online" > $2
while true; do sleep 0.1; done' > printer.zsh
chmod +x printer.zsh

# region: new-session
# focus: POSIX::setsid()
perl -MPOSIX -e 'POSIX::setsid() != -1 or die "setsid: $!\n"; exec @ARGV or die "exec: $!\n"' \
  zsh -c '
    ./printer.zsh counter status-counter.txt &
    ./printer.zsh fridge  status-fridge.txt &
    ./printer.zsh otc     status-otc.txt &
    wait
  ' &
leader=$!
workers+=( $leader )
until [[ -s status-counter.txt && -s status-fridge.txt && -s status-otc.txt ]]; do
  (( SECONDS < 5 )) || { print -u2 "workers did not start"; exit 1; }
  sleep 0.02
done
# endregion: new-session

# region: confirm-group
# focus: ps -o pgid=
pgid=$(ps -o pgid= -p $leader | tr -d ' ')
[[ $pgid == $leader ]] || { print -u2 "unexpected process group"; exit 1; }
print "== labelling batch has a shared process group"
typeset -a kids=( ${(f)"$(pgrep -P $leader)"} )
for kid in $kids; do
  kid_pgid=$(ps -o pgid= -p $kid | tr -d ' ')
  station=$(ps -o args= -p $kid | awk '{ print $(NF-1) }')
  print "  $station same_group=$(( kid_pgid == pgid ))"
done | sort
# endregion: confirm-group

# region: kill-group
# focus: kill -TERM -- -$pgid
print "== one TERM to the whole group:"
kill -TERM -- -$pgid
wait $leader 2>/dev/null || true
workers=()
deadline=$(( SECONDS + 5 ))
for station in counter fridge otc; do
  until [[ $(< status-$station.txt) == stopped ]]; do
    (( SECONDS < deadline )) || { print -u2 "$station did not stop"; exit 1; }
    sleep 0.02
  done
  print "  $station: $(< status-$station.txt)"
done
# endregion: kill-group
