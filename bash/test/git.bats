#!/usr/bin/env bats
# Tests for git.sh's branch and working-tree checks, in a temp repository.

setup() {
  source "$BATS_TEST_DIRNAME/../lib/git.sh"
  cd "$BATS_TEST_TMPDIR"
  git init -q -b main repo
  cd repo
  git -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m init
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

@test "git_require_clean: untracked file: exits with an error" {
  touch new-file

  run git_require_clean

  [ "$status" -eq 1 ]
  [[ "$output" == *"uncommitted changes"* ]]
}

@test "git_require_branch: other branch checked out: names both branches" {
  git checkout -q -b feature

  run git_require_branch main

  [ "$status" -eq 1 ]
  [[ "$output" == *"Run this on main; feature is checked out." ]]
}
