#!/usr/bin/env bats
# Tests for systemd.sh. A stub systemctl answers is-enabled and is-active from the environment and records
# every other call.

load stub

setup() {
  source "$BATS_TEST_DIRNAME/../lib/systemd.sh"
  stub_init
  stub_sudo
  stub_command systemctl <<'BODY'
case "$1" in
is-enabled) [[ "$SERVICE_ENABLED" == "yes" ]] ;;
is-active) [[ "$SERVICE_ACTIVE" == "yes" ]] ;;
*) echo "systemctl $*" >>"$STUB_CALLS" ;;
esac
BODY
}

@test "systemd_ensure_started: service disabled and stopped: enables then starts it" {
  export SERVICE_ENABLED=no SERVICE_ACTIVE=no

  run systemd_ensure_started docker

  [ "$status" -eq 0 ]
  [ "$(stub_calls)" == $'systemctl enable docker\nsystemctl start docker' ]
}

@test "systemd_ensure_started: service enabled but stopped: only starts it" {
  export SERVICE_ENABLED=yes SERVICE_ACTIVE=no

  run systemd_ensure_started docker

  [ "$status" -eq 0 ]
  [ "$(stub_calls)" == "systemctl start docker" ]
}

@test "systemd_ensure_started: service enabled and active: changes nothing" {
  export SERVICE_ENABLED=yes SERVICE_ACTIVE=yes

  run systemd_ensure_started docker

  [ "$status" -eq 0 ]
  [ -z "$(stub_calls)" ]
}
