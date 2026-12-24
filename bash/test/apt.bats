#!/usr/bin/env bats
# Tests for apt.sh. Stubs stand in for dpkg, apt-get and sudo, so nothing is installed.

load stub

setup() {
  source "$BATS_TEST_DIRNAME/../lib/apt.sh"
  stub_init
  stub_sudo
  stub_recorder apt-get
  export INSTALLED_PKG="curl"
  stub_command dpkg <<<'[[ "$1" == "-s" && "$2" == "$INSTALLED_PKG" ]]'
}

update_twice() {
  apt_update_once
  apt_update_once
}

@test "apt_ensure_pkg: package already installed: runs no apt-get" {
  run apt_ensure_pkg "$INSTALLED_PKG"

  [ "$status" -eq 0 ]
  [ -z "$(stub_calls)" ]
}

@test "apt_ensure_pkg: package missing: updates then installs it" {
  run apt_ensure_pkg jq

  [ "$status" -eq 0 ]
  [ "$(stub_calls)" == $'apt-get update -y\napt-get install -y jq' ]
}

@test "apt_update_once: called twice: runs apt-get update once" {
  run update_twice

  [ "$status" -eq 0 ]
  [ "$(stub_calls)" == "apt-get update -y" ]
}
