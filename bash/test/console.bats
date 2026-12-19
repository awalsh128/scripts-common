#!/usr/bin/env bats
# Tests for console.sh. Output is captured by bats, so stdout is never a terminal here.

setup() {
  source "$BATS_TEST_DIRNAME/../lib/console.sh"
}

@test "console_info: output not a terminal: prints without colour codes" {
  run console_info "hello"

  [ "$status" -eq 0 ]
  [[ "$output" =~ ^\[[0-9]{2}:[0-9]{2}:[0-9]{2}\]\ hello$ ]]
}

@test "console_die: DIE_STATUS set: exits with that status after printing" {
  DIE_STATUS=3

  run console_die "broken"

  [ "$status" -eq 3 ]
  [[ "$output" == *"broken" ]]
}

@test "console_step: any title: prints an arrow heading" {
  run console_step "Build"

  [ "${lines[0]}" == "==> Build" ]
}

@test "console_manual: any text: prints a MANUAL marker" {
  run console_manual "Open the console"

  [ "${lines[0]}" == "[MANUAL] Open the console" ]
}
