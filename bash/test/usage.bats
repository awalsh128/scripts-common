#!/usr/bin/env bats
# Tests for usage.sh.

setup() {
  source "$BATS_TEST_DIRNAME/../lib/usage.sh"
  SCRIPT="$BATS_TEST_TMPDIR/tool.sh"
}

@test "usage_from_header: shebang and header comment: prints the comment without markers" {
  printf '%s\n' '#!/usr/bin/env bash' '# Does a thing.' '#' '#   tool.sh <arg>' '' '# not part of the header' 'echo hi' >"$SCRIPT"

  run usage_from_header "$SCRIPT"

  [ "$status" -eq 0 ]
  [ "$output" == $'Does a thing.\n\n  tool.sh <arg>' ]
}

@test "usage_from_header: no shebang: prints the comment from the first line" {
  printf '%s\n' '# Does a thing.' 'echo hi' >"$SCRIPT"

  run usage_from_header "$SCRIPT"

  [ "$output" == "Does a thing." ]
}

@test "usage_from_header: no file given: prints the running script's header" {
  printf '%s\n' '#!/usr/bin/env bash' '# Runs itself.' "source '$BATS_TEST_DIRNAME/../lib/usage.sh'" \
    'usage_from_header' >"$SCRIPT"

  run bash "$SCRIPT"

  [ "$status" -eq 0 ]
  [ "$output" == "Runs itself." ]
}
