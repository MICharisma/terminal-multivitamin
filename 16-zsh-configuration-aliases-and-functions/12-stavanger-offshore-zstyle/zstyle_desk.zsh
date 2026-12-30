#!/usr/bin/env zsh
# zsh configuration, aliases, and functions · 12 · Stavanger offshore zstyle
#
# Teaches:
#   - `zstyle ':context:' key value` stores settings for completion and other modules
#   - `zstyle -g` reads a value back; `zstyle -L` lists them as re-runnable commands
#   - offshore desks pin completion matcher and vcs_info formats without editing functions
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/stavanger-offshore-zsh.XXXXXX")
trap 'rm -rf -- "$workdir"' EXIT
cd -- "$workdir"

zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
zstyle ':vcs_info:git:*' formats '%b'
zstyle ':vcs_info:git:*' actionformats '%b|%a'

local_matcher=
zstyle -g local_matcher ':completion:*' matcher-list
print "completion matcher: $local_matcher"

print "== desk zstyles as assignable lines:"
zstyle -L ':completion:*' matcher-list
zstyle -L ':vcs_info:git:*'
