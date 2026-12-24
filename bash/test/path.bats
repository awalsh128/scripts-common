#!/usr/bin/env bats
# Tests for path.sh, using a script written into a temp git repository. The script calls the function named
# by its first argument, so each test sees the path that function resolves for a calling script.

setup() {
  REPO="$BATS_TEST_TMPDIR/repo"
  mkdir -p "$REPO/scripts"
  git -C "$REPO" init -q
  cat >"$REPO/scripts/where.sh" <<SCRIPT
#!/usr/bin/env bash
source "$BATS_TEST_DIRNAME/../lib/path.sh"
"\$@"
SCRIPT
  REPO="$(cd "$REPO" && pwd -P)"
}

@test "path_script_dir: run from another folder: prints the script's own folder" {
  cd "$BATS_TEST_TMPDIR" || return

  run bash "$REPO/scripts/where.sh" path_script_dir

  [ "$status" -eq 0 ]
  [ "$output" == "$REPO/scripts" ]
}

@test "path_script_dir: run through a symlink: prints the real file's folder" {
  ln -s "$REPO/scripts/where.sh" "$BATS_TEST_TMPDIR/link.sh"

  run bash "$BATS_TEST_TMPDIR/link.sh" path_script_dir

  [ "$output" == "$REPO/scripts" ]
}

@test "path_repo_root: no folder given, run from another folder: prints the script's repository root" {
  cd "$BATS_TEST_TMPDIR" || return

  run bash "$REPO/scripts/where.sh" path_repo_root

  [ "$status" -eq 0 ]
  [ "$output" == "$REPO" ]
}

@test "path_repo_root: folder inside a repository given: prints that repository's root" {
  source "$BATS_TEST_DIRNAME/../lib/path.sh"

  run path_repo_root "$REPO/scripts"

  [ "$status" -eq 0 ]
  [ "$output" == "$REPO" ]
}

@test "path_repo_root: folder outside a repository: fails" {
  source "$BATS_TEST_DIRNAME/../lib/path.sh"
  mkdir -p "$BATS_TEST_TMPDIR/plain"

  run path_repo_root "$BATS_TEST_TMPDIR/plain"

  [ "$status" -ne 0 ]
}
