#!/usr/bin/env zsh
# HTTP with curl · 07 · Tromsø aurora forecast timing
#
# Teaches:
#   - `curl -o` keeps the forecast in a file while `-w` sends the status, media type and byte count to standard output
#   - `${(f)summary}` gives each measurement one line
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/tromso-aurora.XXXXXX")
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

mkdir -p www
cp "${0:A:h}/fixtures/forecast.json" www/forecast.json

coproc python3 "${0:A:h:h}/serve_static.py"
server_pid=$!
read -p -t 5 port || { print -u2 "The local server did not start"; exit 1; }
export no_proxy=127.0.0.1
base="http://127.0.0.1:${port}"

print "== aurora forecast metrics"

# region: write-out
# focus: curl -q -fsS -w
summary=$(curl -q -fsS -w 'http_code=%{http_code}\ncontent_type=%{content_type}\nsize_download=%{size_download}\n' \
  -o forecast.json "$base/forecast.json")
# endregion: write-out

# region: show-forecast
# focus: sed
sed 's/^/  body:/' forecast.json
# endregion: show-forecast

# region: show-metrics
# focus: ${(f)summary}
for metric in ${(f)summary}; do
  print -r -- "  $metric"
done
# endregion: show-metrics
