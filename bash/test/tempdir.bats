#!/usr/bin/env bats
# Tests for tempdir.sh. Each case runs a child bash so its EXIT trap fires.

@test "tempdir_make and tempdir_make_file: script exits: both paths are removed" {
  run bash -c "source '$BATS_TEST_DIRNAME/../lib/tempdir.sh'; tempdir_make D; tempdir_make_file F; echo \"\$D \$F\"; [ -d \"\$D\" ] && [ -f \"\$F\" ]"

  [ "$status" -eq 0 ]
  read -r dir file <<<"$output"
  [ ! -e "$dir" ]
  [ ! -e "$file" ]
}

@test "tempdir_make: EXIT trap set earlier: earlier trap still runs" {
  run bash -c "trap 'echo earlier-trap' EXIT; source '$BATS_TEST_DIRNAME/../lib/tempdir.sh'; tempdir_make D"

  [ "$output" == "earlier-trap" ]
}
