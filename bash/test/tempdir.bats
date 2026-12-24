#!/usr/bin/env bats
# Tests for tempdir.sh. Each case runs a child bash script so its EXIT trap fires.

setup() {
  SCRIPT="$BATS_TEST_TMPDIR/script.sh"
  echo "source '$BATS_TEST_DIRNAME/../lib/tempdir.sh'" >"$SCRIPT"
}

@test "tempdir_make: script exits: the directory existed and is removed" {
  echo 'tempdir_make WORK; echo "$WORK"; [[ -d "$WORK" ]]' >>"$SCRIPT"

  run bash "$SCRIPT"

  [ "$status" -eq 0 ]
  [ ! -e "$output" ]
}

@test "tempdir_make_file: script exits: the file existed and is removed" {
  echo 'tempdir_make_file LOG; echo "$LOG"; [[ -f "$LOG" ]]' >>"$SCRIPT"

  run bash "$SCRIPT"

  [ "$status" -eq 0 ]
  [ ! -e "$output" ]
}

@test "tempdir_make: no variable named: stores the path in TMP_DIR" {
  echo 'tempdir_make; [[ -d "$TMP_DIR" ]]' >>"$SCRIPT"

  run bash "$SCRIPT"

  [ "$status" -eq 0 ]
}

@test "tempdir_make_file: no variable named: stores the path in TMP_FILE" {
  echo 'tempdir_make_file; [[ -f "$TMP_FILE" ]]' >>"$SCRIPT"

  run bash "$SCRIPT"

  [ "$status" -eq 0 ]
}

# Regression: a variable named like one of the function's locals was never set for the caller.
@test "tempdir_make: variable named dir: stores the path in it" {
  echo 'tempdir_make dir; [[ -d "$dir" ]]' >>"$SCRIPT"

  run bash "$SCRIPT"

  [ "$status" -eq 0 ]
}

@test "tempdir_make: EXIT trap set earlier: earlier trap still runs" {
  echo "trap 'echo earlier-trap' EXIT" >"$SCRIPT.body"
  cat "$SCRIPT" >>"$SCRIPT.body"
  echo 'tempdir_make WORK' >>"$SCRIPT.body"

  run bash "$SCRIPT.body"

  [ "$output" == "earlier-trap" ]
}

# Regression: quotes in the earlier trap were kept in their escaped form, which made the chained trap a
# syntax error.
@test "tempdir_make: earlier EXIT trap holds quotes: earlier trap still runs" {
  echo "trap \"echo 'earlier trap'\" EXIT" >"$SCRIPT.body"
  cat "$SCRIPT" >>"$SCRIPT.body"
  echo 'tempdir_make WORK' >>"$SCRIPT.body"

  run bash "$SCRIPT.body"

  [ "$output" == "earlier trap" ]
}
