#!/usr/bin/env bats
# Tests for gh.sh. A stub gh on PATH stands in for the GitHub API and records its arguments.

setup() {
  source "$BATS_TEST_DIRNAME/../lib/gh.sh"
  mkdir -p "$BATS_TEST_TMPDIR/bin"
  cat >"$BATS_TEST_TMPDIR/bin/gh" <<'STUB'
#!/usr/bin/env bash
case "$1" in
  repo) echo "owner/current" ;;
  api) echo "$2" >"$BATS_TEST_TMPDIR/api-path"; echo "trunk" ;;
esac
STUB
  chmod +x "$BATS_TEST_TMPDIR/bin/gh"
  PATH="$BATS_TEST_TMPDIR/bin:$PATH"
}

@test "gh_default_branch: no repo given: asks about the current repo" {
  run gh_default_branch

  [ "$output" == "trunk" ]
  [ "$(cat "$BATS_TEST_TMPDIR/api-path")" == "repos/owner/current" ]
}

@test "gh_default_branch: repo given: asks about that repo" {
  run gh_default_branch other/repo

  [ "$(cat "$BATS_TEST_TMPDIR/api-path")" == "repos/other/repo" ]
}
