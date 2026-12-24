#!/usr/bin/env bats
# Tests for snap.sh. A stub snap answers `snap list` and records installs.

load stub

setup() {
  source "$BATS_TEST_DIRNAME/../lib/snap.sh"
  stub_init
  stub_sudo
  export INSTALLED_SNAP="core"
  stub_command snap <<'BODY'
if [[ "$1" == "list" ]]; then
  [[ "$2" == "$INSTALLED_SNAP" ]]
  exit
fi
echo "snap $*" >>"$STUB_CALLS"
BODY
}

@test "snap_ensure: snap already installed: installs nothing" {
  run snap_ensure "$INSTALLED_SNAP"

  [ "$status" -eq 0 ]
  [ -z "$(stub_calls)" ]
}

@test "snap_ensure: snap missing, extra args given: installs it with those args" {
  run snap_ensure code --classic

  [ "$status" -eq 0 ]
  [ "$(stub_calls)" == "snap install code --classic" ]
}
