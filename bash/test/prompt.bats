#!/usr/bin/env bats
# Tests for prompt.sh. stdin is redirected from /dev/null, so it is never a terminal.

setup() {
  source "$BATS_TEST_DIRNAME/../lib/prompt.sh"
}

@test "prompt_confirm: no terminal, default n: answers no" {
  run prompt_confirm "Delete?" </dev/null

  [ "$status" -eq 1 ]
}

@test "prompt_confirm: no terminal, default y: answers yes" {
  run prompt_confirm "Continue?" y </dev/null

  [ "$status" -eq 0 ]
}

@test "prompt_typed: no terminal: refuses" {
  run prompt_typed "wipe history" </dev/null

  [ "$status" -eq 1 ]
}

@test "prompt_pause: no terminal: returns at once" {
  run prompt_pause </dev/null

  [ "$status" -eq 0 ]
}
