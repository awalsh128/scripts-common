#!/usr/bin/env bats
# Tests for dryrun.sh.

setup() {
  source "$BATS_TEST_DIRNAME/../lib/dryrun.sh"
  MARKER="$BATS_TEST_TMPDIR/ran"
}

@test "dryrun_enabled: DRY_RUN is 1: succeeds" {
  DRY_RUN=1

  run dryrun_enabled

  [ "$status" -eq 0 ]
}

@test "dryrun_enabled: DRY_RUN is true: succeeds" {
  DRY_RUN=true

  run dryrun_enabled

  [ "$status" -eq 0 ]
}

@test "dryrun_enabled: DRY_RUN unset: fails" {
  unset DRY_RUN

  run dryrun_enabled

  [ "$status" -eq 1 ]
}

@test "dryrun_enabled: DRY_RUN is 0: fails" {
  DRY_RUN=0

  run dryrun_enabled

  [ "$status" -eq 1 ]
}

@test "dryrun_enabled: DRY_RUN is false: fails" {
  DRY_RUN=false

  run dryrun_enabled

  [ "$status" -eq 1 ]
}

@test "dryrun_run: DRY_RUN unset: prints and runs the command" {
  unset DRY_RUN

  run dryrun_run touch "$MARKER"

  [ "${lines[0]}" == "+ touch $MARKER" ]
  [ -f "$MARKER" ]
}

@test "dryrun_run: DRY_RUN set: prints without running" {
  DRY_RUN=1

  run dryrun_run touch "$MARKER"

  [ "$output" == "+ touch $MARKER" ]
  [ ! -e "$MARKER" ]
}

@test "dryrun_run: command fails: returns its status" {
  unset DRY_RUN

  run dryrun_run false

  [ "$status" -eq 1 ]
}
