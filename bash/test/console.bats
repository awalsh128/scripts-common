#!/usr/bin/env bats
# Tests for console.sh. Output is captured by bats, so stdout is never a terminal here.

readonly RULE_H1="================================================="
readonly RULE_H2="-------------------------------------------------"

setup() {
  source "$BATS_TEST_DIRNAME/../lib/console.sh"
}

error_without_stderr() {
  console_error "lost" 2>/dev/null
}

@test "console_info: output not a terminal: prints without colour codes" {
  run console_info "hello"

  [ "$status" -eq 0 ]
  [[ "$output" =~ ^\[[0-9]{2}:[0-9]{2}:[0-9]{2}\]\ hello$ ]]
}

@test "console_note: output not a terminal: prints the timestamped text" {
  run console_note "careful"

  [[ "$output" =~ ^\[[0-9]{2}:[0-9]{2}:[0-9]{2}\]\ careful$ ]]
}

@test "console_error: stderr discarded: prints nothing to stdout" {
  run error_without_stderr

  [ -z "$output" ]
}

@test "console_die: DIE_STATUS unset: exits with status 1" {
  unset DIE_STATUS

  run console_die "broken"

  [ "$status" -eq 1 ]
}

@test "console_h1: any title: prints the title between two rules" {
  run console_h1 "Install"

  [ "${lines[0]}" == "$RULE_H1" ]
  [ "${lines[1]}" == "  Install" ]
  [ "${lines[2]}" == "$RULE_H1" ]
}

@test "console_h2: any title: prints the title above one rule" {
  run console_h2 "Packages"

  [ "${lines[0]}" == "Packages" ]
  [ "${lines[1]}" == "$RULE_H2" ]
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
