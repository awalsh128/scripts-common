#!/usr/bin/env bats
# Tests for user.sh. Stubs stand in for sudo, id, usermod and getent, so no account is read or changed.
# user_run_as and user_run_as_target are not covered: they start a login shell, which reads the profile of
# whoever runs the tests.

load stub

setup() {
  source "$BATS_TEST_DIRNAME/../lib/user.sh"
  stub_init
  stub_sudo
  stub_recorder usermod
  export MEMBER_GROUPS="alice sudo docker-users"
  stub_command id <<<'echo "$MEMBER_GROUPS"'
  export HOME_DIR="$BATS_TEST_TMPDIR/home"
  mkdir -p "$HOME_DIR"
  stub_command getent <<<'echo "$2:x:1000:1000::$HOME_DIR:/bin/bash"'
  unset TARGET_USER SUDO_USER
}

# Prints what user_resolve_target set.
print_target() {
  user_resolve_target "$@"
  echo "$USER_TARGET $USER_TARGET_HOME"
}

@test "user_run_root: any command: runs it and passes its output through" {
  run user_run_root echo "as root"

  [ "$status" -eq 0 ]
  [ "$output" == "as root" ]
}

@test "user_ensure_group: user already in the group: changes nothing" {
  run user_ensure_group alice sudo

  [ "$status" -eq 0 ]
  [ -z "$(stub_calls)" ]
}

@test "user_ensure_group: user not in the group: adds them" {
  run user_ensure_group alice docker

  [ "$status" -eq 0 ]
  [ "$(stub_calls)" == "usermod -aG docker alice" ]
}

@test "user_resolve_target: TARGET_USER and SUDO_USER set: picks TARGET_USER and its home" {
  export TARGET_USER=deploy SUDO_USER=alice

  run print_target

  [ "$status" -eq 0 ]
  [ "$output" == "deploy $HOME_DIR" ]
}

@test "user_resolve_target: only SUDO_USER set: picks the user who ran sudo" {
  export SUDO_USER=alice

  run print_target

  [ "$output" == "alice $HOME_DIR" ]
}

@test "user_resolve_target: neither set: picks the current user" {
  USER=bob

  run print_target

  [ "$output" == "bob $HOME_DIR" ]
}

@test "user_resolve_target: --reject-root and target is root: exits with an error" {
  export TARGET_USER=root

  run print_target --reject-root

  [ "$status" -eq 1 ]
  [[ "$output" == *"Run as a normal user"* ]]
}

@test "user_resolve_target: home directory does not exist: exits with an error" {
  export TARGET_USER=ghost
  HOME_DIR="$BATS_TEST_TMPDIR/no-such-home"

  run print_target

  [ "$status" -eq 1 ]
  [[ "$output" == *"Could not resolve home directory for user: ghost" ]]
}
