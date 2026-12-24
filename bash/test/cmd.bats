#!/usr/bin/env bats
# Tests for cmd.sh.

setup() {
  source "$BATS_TEST_DIRNAME/../lib/cmd.sh"
}

@test "cmd_exists: command on PATH: succeeds" {
  run cmd_exists bash

  [ "$status" -eq 0 ]
}

@test "cmd_exists: command not on PATH: fails" {
  run cmd_exists no-such-command-xyz

  [ "$status" -eq 1 ]
}

@test "cmd_require: missing command, no hint: fails and names the command" {
  run cmd_require no-such-command-xyz

  [ "$status" -eq 1 ]
  [[ "$output" == *"Required command not found: no-such-command-xyz" ]]
}

@test "cmd_require: missing command with hint: fails and names both" {
  run cmd_require no-such-command-xyz "Install it with apt"

  [ "$status" -eq 1 ]
  [[ "$output" == *"Required command not found: no-such-command-xyz. Install it with apt" ]]
}

@test "cmd_require: existing command: succeeds silently" {
  run cmd_require bash

  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "cmd_first_of: first missing, second present: prints the second" {
  run cmd_first_of no-such-command-xyz bash sh

  [ "$status" -eq 0 ]
  [ "$output" == "bash" ]
}

@test "cmd_first_of: none present: fails with no output" {
  run cmd_first_of no-such-command-xyz no-such-command-abc

  [ "$status" -eq 1 ]
  [ -z "$output" ]
}
