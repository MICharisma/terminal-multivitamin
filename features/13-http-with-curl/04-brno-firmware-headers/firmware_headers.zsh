#!/usr/bin/env zsh
# HTTP with curl · 04 · Brno firmware board headers
#
# Teaches:
#   - `curl -H` sends one or more custom request headers with each call
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/brno-firmware.XXXXXX")
server_pid=
cleanup() {
  if [[ -n $server_pid ]]; then
    kill "$server_pid" 2>/dev/null || true
    wait "$server_pid" 2>/dev/null || true
  fi
  rm -rf -- "$workdir"
}
trap cleanup EXIT
cd -- "$workdir"

coproc python3 "${0:A:h}/fixtures/echo_headers.py"
server_pid=$!
read -p -t 5 port || { print -u2 "The local server did not start"; exit 1; }
export no_proxy=127.0.0.1
base="http://127.0.0.1:${port}"
# region: boards
# focus: probes=(
typeset -a probes
probes=(
  "alpha-relay|r12"
  "beta-sensor|r7"
  "gamma-motor|r9"
)
# endregion: boards

print "== firmware probes"
for probe in $probes; do
  # region: parts
  # focus: ${probe%%|*}
  board=${probe%%|*}
  rev=${probe#*|}
  # endregion: parts
  # region: header-loop
  # focus: -H "X-Board-Id:
  reply=$(curl -q -fsS -H "X-Board-Id: $board" -H "X-Firmware-Rev: $rev" "$base/probe")
  print "  $reply"
  # endregion: header-loop
done
