#!/usr/bin/env bats
# Tests for docker.sh. Stubs stand in for docker and for the system tools docker_ensure reaches through the
# apt, systemd and user modules.

load stub

setup() {
  source "$BATS_TEST_DIRNAME/../lib/docker.sh"
  stub_init
  stub_sudo
  export EXISTING_CONTAINERS=""
  stub_command docker <<'BODY'
if [[ "$1" == "ps" ]]; then
  printf '%s\n' $EXISTING_CONTAINERS
  exit
fi
echo "docker $*" >>"$STUB_CALLS"
BODY
}

@test "docker_recreate_container: no container with the name: only runs it" {
  run docker_recreate_container web -p 80:80 nginx

  [ "$status" -eq 0 ]
  [ "$(stub_calls)" == "docker run -d --name web -p 80:80 nginx" ]
}

@test "docker_recreate_container: container with the name exists: removes it, then runs it" {
  EXISTING_CONTAINERS="db web"

  run docker_recreate_container web nginx

  [ "$status" -eq 0 ]
  [ "$(stub_calls)" == $'docker rm -f web\ndocker run -d --name web nginx' ]
}

@test "docker_recreate_container: only a longer name exists: removes nothing" {
  EXISTING_CONTAINERS="web-2"

  run docker_recreate_container web nginx

  [ "$status" -eq 0 ]
  [ "$(stub_calls)" == "docker run -d --name web nginx" ]
}

@test "docker_ensure: fresh machine: installs docker.io, starts the service and adds the user to the group" {
  stub_recorder apt-get usermod
  stub_command dpkg <<<'exit 1'
  stub_command id <<<'echo "alice"'
  stub_command systemctl <<'BODY'
case "$1" in
is-enabled | is-active) exit 1 ;;
*) echo "systemctl $*" >>"$STUB_CALLS" ;;
esac
BODY
  local -r expected_calls="apt-get update -y
apt-get install -y docker.io
systemctl enable docker
systemctl start docker
usermod -aG docker alice"

  run docker_ensure alice

  [ "$status" -eq 0 ]
  [ "$(stub_calls)" == "$expected_calls" ]
}
