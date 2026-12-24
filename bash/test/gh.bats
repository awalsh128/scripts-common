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
  # curl stands in for the redirect of a repository's latest-release page: it records its arguments and
  # prints where the page ends up, or fails like a timed-out request when there is no page.
  cat >"$BATS_TEST_TMPDIR/bin/curl" <<'STUB'
#!/usr/bin/env bash
echo "$*" >"$BATS_TEST_TMPDIR/curl-args"
[[ -n "${RELEASE_PAGE:-}" ]] || exit 28
printf '%s' "$RELEASE_PAGE"
STUB
  chmod +x "$BATS_TEST_TMPDIR/bin/curl"
  PATH="$BATS_TEST_TMPDIR/bin:$PATH"
}

@test "gh_current_repo: inside a repository: prints its owner/name" {
  run gh_current_repo

  [ "$status" -eq 0 ]
  [ "$output" == "owner/current" ]
}

@test "gh_default_branch: no repo given: asks about the current repo" {
  run gh_default_branch

  [ "$output" == "trunk" ]
  [ "$(cat "$BATS_TEST_TMPDIR/api-path")" == "repos/owner/current" ]
}

@test "gh_default_branch: repo given: asks about that repo" {
  run gh_default_branch other/repo

  [ "$output" == "trunk" ]
  [ "$(cat "$BATS_TEST_TMPDIR/api-path")" == "repos/other/repo" ]
}

@test "gh_latest_release_tag: repository has a release: prints its tag" {
  export RELEASE_PAGE="https://github.com/owner/repo/releases/tag/v1.2.3"

  run gh_latest_release_tag owner/repo

  [ "$status" -eq 0 ]
  [ "$output" == "v1.2.3" ]
}

@test "gh_latest_release_tag: repository has no release: fails with no output" {
  export RELEASE_PAGE="https://github.com/owner/repo/releases"

  run gh_latest_release_tag owner/repo

  [ "$status" -eq 1 ]
  [ -z "$output" ]
}

@test "gh_latest_release_tag: no timeout given: gives curl 20 seconds" {
  export RELEASE_PAGE="https://github.com/owner/repo/releases/tag/v1.2.3"

  run gh_latest_release_tag owner/repo

  [[ "$(cat "$BATS_TEST_TMPDIR/curl-args")" == *"--max-time 20 "* ]]
}

@test "gh_latest_release_tag: timeout given: gives curl that many seconds" {
  export RELEASE_PAGE="https://github.com/owner/repo/releases/tag/v1.2.3"

  run gh_latest_release_tag owner/repo 5

  [[ "$(cat "$BATS_TEST_TMPDIR/curl-args")" == *"--max-time 5 "* ]]
}

@test "gh_latest_release_tag: GitHub does not answer in time: fails with no output" {
  unset RELEASE_PAGE

  run gh_latest_release_tag owner/repo

  [ "$status" -eq 1 ]
  [ -z "$output" ]
}
