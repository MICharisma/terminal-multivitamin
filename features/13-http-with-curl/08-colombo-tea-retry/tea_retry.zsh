#!/usr/bin/env zsh
# HTTP with curl · 08 · Colombo tea auction retry
#
# Teaches:
#   - `curl --retry` handles the two temporary 503 responses
#   - `--retry-delay` sets the interval and `--retry-max-time` limits when a retry can start
#   - `-o lot.txt` leaves the successful response ready for the auction desk
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/colombo-tea.XXXXXX")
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

coproc python3 "${0:A:h}/fixtures/retry_server.py"
server_pid=$!
read -p -t 5 port || { print -u2 "The local server did not start"; exit 1; }
export no_proxy=127.0.0.1
base="http://127.0.0.1:${port}"

print "== tea lot sheet"

# region: retry-budget
# focus: --retry-max-time
typeset -a retry_budget=(--retry 5 --retry-delay 1 --retry-max-time 20)
# endregion: retry-budget

# region: retry-lot
# focus: "$retry_budget[@]"
curl -q -fsS "$retry_budget[@]" -o lot.txt "$base/lot"
# endregion: retry-lot

# region: print-lot
# focus: $(< lot.txt)
print -r -- "  $(< lot.txt)"
# endregion: print-lot
