#!/usr/bin/env bats
# Tests for retry.sh. Intervals are 0 so no test sleeps.

setup() {
  source "$BATS_TEST_DIRNAME/../lib/retry.sh"
  COUNT_FILE="$BATS_TEST_TMPDIR/count"
  echo 0 >"$COUNT_FILE"
}

# Succeeds on its third call.
succeed_on_third() {
  local count
  count=$(($(cat "$COUNT_FILE") + 1))
  echo "$count" >"$COUNT_FILE"
  ((count >= 3))
}

@test "retry_until: command succeeds on a later try: succeeds" {
  run retry_until 5 0 succeed_on_third

  [ "$status" -eq 0 ]
  [ "$(cat "$COUNT_FILE")" -eq 3 ]
}

@test "retry_until: timeout 0 and command fails: tries once and fails" {
  run retry_until 0 1 false

  [ "$status" -eq 1 ]
}
