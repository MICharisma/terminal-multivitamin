#!/usr/bin/env zsh
# ssh, scp, and rsync · 09 · Dhaka payments jumpbox mux
#
# Teaches:
#   - `ControlMaster auto` reuses one SSH connection for later sessions
#   - `ControlPath` names the mux socket (keep it in the workdir)
#   - `ControlPersist` keeps the master alive after the first client exits
set -o errexit -o nounset -o pipefail

workdir=$(mktemp -d "${TMPDIR:-/tmp}/paylab-mux.XXXXXX")
trap 'rm -rf -- "$workdir"' EXIT
cd -- "$workdir"

mkdir -p keys mux
ssh-keygen -t ed25519 -f keys/paylab -N '' -q

# Fixed socket name (not %C): the hash embeds absolute paths and changes per machine.
cat > ssh_config <<EOF
Host paylab
  HostName paylab.dhaka.internal
  User deploy
  IdentityFile $workdir/keys/paylab
  ControlMaster auto
  ControlPath $workdir/mux/paylab.sock
  ControlPersist 10m
EOF

show_field() {
  local want=$1 label=$2 line key value
  ssh -G -F ssh_config paylab 2>/dev/null | while IFS= read -r line; do
    key=${line%% *}
    value=${line#* }
    case $key in
      ($want)
        if [[ $want == controlpath ]]; then
          print "$label mux/${value:t}"
        else
          print "$label $value"
        fi
        ;;
    esac
  done
}

print "== paylab mux:"
show_field controlmaster ControlMaster

show_field controlpath ControlPath

show_field controlpersist ControlPersist
