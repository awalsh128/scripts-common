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
