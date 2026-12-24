#!/usr/bin/env bats
# Tests for retry.sh. Intervals are 0 or a few milliseconds so the suite stays fast.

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

# Counts its calls and succeeds.
count_call() {
  echo $(($(cat "$COUNT_FILE") + 1)) >"$COUNT_FILE"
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

@test "retry_until: fractional interval: retries until the command succeeds" {
  run retry_until 5 0.01 succeed_on_third

  [ "$status" -eq 0 ]
  [ "$(cat "$COUNT_FILE")" -eq 3 ]
}

@test "retry_until: interval longer than the time left: tries once and fails" {
  run retry_until 0.5 1 false

  [ "$status" -eq 1 ]
}

@test "retry_until: interval is not a number: fails with status 2" {
  run retry_until 5 fast true

  [ "$status" -eq 2 ]
  [[ "$output" == *"must be seconds"* ]]
}

@test "retry_until: command succeeds on the first try: runs it once" {
  run retry_until 5 1 count_call

  [ "$status" -eq 0 ]
  [ "$(cat "$COUNT_FILE")" -eq 1 ]
}

@test "retry_until: timeout is negative: fails with status 2" {
  run retry_until -1 1 true

  [ "$status" -eq 2 ]
}

@test "retry_until: timeout has no digits before the point: fails with status 2" {
  run retry_until .5 1 true

  [ "$status" -eq 2 ]
}

@test "retry_until: interval has no digits after the point: fails with status 2" {
  run retry_until 5 1. true

  [ "$status" -eq 2 ]
}

@test "retry_until: interval is empty: fails with status 2 without running the command" {
  run retry_until 5 "" count_call

  [ "$status" -eq 2 ]
  [ "$(cat "$COUNT_FILE")" -eq 0 ]
}
