#!/usr/bin/env bats
# Tests for dryrun.sh.

setup() {
  source "$BATS_TEST_DIRNAME/../lib/dryrun.sh"
  MARKER="$BATS_TEST_TMPDIR/ran"
}

@test "dryrun_run: DRY_RUN unset: prints and runs the command" {
  unset DRY_RUN

  run dryrun_run touch "$MARKER"

  [ "${lines[0]}" == "+ touch $MARKER" ]
  [ -f "$MARKER" ]
}

@test "dryrun_run: DRY_RUN set: prints without running" {
  for value in 1 true; do
    DRY_RUN="$value"

    run dryrun_run touch "$MARKER"

    [ "$output" == "+ touch $MARKER" ]
    [ ! -e "$MARKER" ]
  done
}
