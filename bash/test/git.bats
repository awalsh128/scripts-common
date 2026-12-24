#!/usr/bin/env bats
# Tests for git.sh in temp repositories. The repository made in setup is the current directory for the branch
# and working-tree checks, and the origin that git_sync_repo clones.

setup() {
  source "$BATS_TEST_DIRNAME/../lib/git.sh"
  # Keep the tester's own git settings, such as commit signing, out of the tests.
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
  export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
  ORIGIN="$BATS_TEST_TMPDIR/repo"
  CHECKOUT="$BATS_TEST_TMPDIR/work/checkout"
  git init -q -b main "$ORIGIN"
  cd "$ORIGIN" || return
  git commit -q --allow-empty -m init
}

@test "git_sync_repo: folder missing: clones into it at the branch's commit" {
  run git_sync_repo "$CHECKOUT" "$ORIGIN" main

  [ "$status" -eq 0 ]
  [ "$(git -C "$CHECKOUT" rev-parse HEAD)" == "$(git rev-parse main)" ]
}

@test "git_sync_repo: branch moved since the last sync: moves the checkout to the new commit" {
  git_sync_repo "$CHECKOUT" "$ORIGIN" main
  git commit -q --allow-empty -m second

  run git_sync_repo "$CHECKOUT" "$ORIGIN" main

  [ "$status" -eq 0 ]
  [ "$(git -C "$CHECKOUT" rev-parse HEAD)" == "$(git rev-parse main)" ]
}

@test "git_sync_repo: checkout already at the given commit: succeeds without reaching the origin" {
  local commit
  commit="$(git rev-parse HEAD)"
  git_sync_repo "$CHECKOUT" "$ORIGIN" "$commit"
  cd "$BATS_TEST_TMPDIR" || return
  rm -rf "$ORIGIN"

  run git_sync_repo "$CHECKOUT" "$ORIGIN" "$commit"

  [ "$status" -eq 0 ]
  [ "$(git -C "$CHECKOUT" rev-parse HEAD)" == "$commit" ]
}

@test "git_current_branch: on a branch: prints its name" {
  run git_current_branch

  [ "$status" -eq 0 ]
  [ "$output" == "main" ]
}

@test "git_current_branch: detached HEAD: fails" {
  git checkout -q --detach

  run git_current_branch

  [ "$status" -eq 1 ]
}

@test "git_require_clean: nothing changed: succeeds silently" {
  run git_require_clean

  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "git_require_clean: untracked file: exits with an error" {
  touch new-file

  run git_require_clean

  [ "$status" -eq 1 ]
  [[ "$output" == *"uncommitted changes"* ]]
}

@test "git_require_branch: that branch checked out: succeeds silently" {
  run git_require_branch main

  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "git_require_branch: other branch checked out: names both branches" {
  git checkout -q -b feature

  run git_require_branch main

  [ "$status" -eq 1 ]
  [[ "$output" == *"Run this on main; feature is checked out." ]]
}

@test "git_require_branch: detached HEAD: says so in the error" {
  git checkout -q --detach

  run git_require_branch main

  [ "$status" -eq 1 ]
  [[ "$output" == *"Run this on main; (detached HEAD) is checked out." ]]
}
