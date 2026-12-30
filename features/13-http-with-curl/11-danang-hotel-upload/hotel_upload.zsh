#!/usr/bin/env zsh
# HTTP with curl · 11 · Da Nang hotel folio upload
#
# Teaches:
#   - `curl -F` builds a multipart/form-data body (file fields use @path)
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/danang-hotel.XXXXXX")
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

# region: folio
# focus: guest-card.txt
cp "${0:A:h}/fixtures/guest-card.txt" guest-card.txt
# endregion: folio

coproc python3 "${0:A:h}/fixtures/echo_upload.py"
server_pid=$!
read -p -t 5 port || { print -u2 "The local server did not start"; exit 1; }
export no_proxy=127.0.0.1
base="http://127.0.0.1:${port}"

# region: multipart-upload
# focus: curl -q -sS -F
upload_folio() {
  emulate -L zsh
  setopt local_options err_return
  local card=$1
  curl -q -sS -F "folio=@${card};type=text/plain" -F "desk=front-office" "$base/folios"
}

# endregion: multipart-upload

# region: receipt
# focus: upload_folio guest-card.txt
print "== guest folio"
upload_folio guest-card.txt | while IFS= read -r line; do
  print "  $line"
done
# endregion: receipt
