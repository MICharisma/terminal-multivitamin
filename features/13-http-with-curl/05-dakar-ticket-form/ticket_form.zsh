#!/usr/bin/env zsh
# HTTP with curl · 05 · Dakar festival ticket form
#
# Teaches:
#   - `curl -d` posts application/x-www-form-urlencoded fields
#   - `--data-urlencode` percent-encodes values that contain spaces or punctuation
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/dakar-tickets.XXXXXX")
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

cp "${0:A:h}/fixtures/ticket-plan.txt" ticket-plan.txt

coproc python3 "${0:A:h}/fixtures/echo_form.py"
server_pid=$!
read -p -t 5 port || { print -u2 "The local server did not start"; exit 1; }
export no_proxy=127.0.0.1
base="http://127.0.0.1:${port}"

# region: post-fields
# focus: curl -q -sS -d
print "== fixed seats hold"
reply=$(curl -q -sS -d 'artist=Orchestra+Baobab' -d 'night=soundcheck' -d 'seats=1' "$base/hold")
print "  $reply"
# endregion: post-fields

print "== plan file holds"
# region: read-plan
# focus: IFS='|'
while IFS='|' read -r artist night seats; do
# endregion: read-plan
  # region: encode-plan
  # focus: --data-urlencode
  reply=$(curl -q -sS \
    --data-urlencode "artist=$artist" \
    --data-urlencode "night=$night" \
    --data-urlencode "seats=$seats" \
    "$base/hold")
  # endregion: encode-plan
  print "  $reply"
done < ticket-plan.txt
