#!/usr/bin/env bats
# Tests for path.sh, using a script written into a temp git repository.

setup() {
  REPO="$BATS_TEST_TMPDIR/repo"
  mkdir -p "$REPO/scripts"
  git -C "$REPO" init -q
  cat >"$REPO/scripts/where.sh" <<SCRIPT
#!/usr/bin/env bash
source "$BATS_TEST_DIRNAME/../lib/path.sh"
echo "\$(path_script_dir) \$(path_repo_root)"
SCRIPT
  REPO="$(cd "$REPO" && pwd -P)"
}

@test "path_script_dir and path_repo_root: run from another folder: resolve the script's own location" {
  cd "$BATS_TEST_TMPDIR"

  run bash "$REPO/scripts/where.sh"

  [ "$status" -eq 0 ]
  [ "$output" == "$REPO/scripts $REPO" ]
}

@test "path_script_dir: run through a symlink: resolves the real file's folder" {
  ln -s "$REPO/scripts/where.sh" "$BATS_TEST_TMPDIR/link.sh"

  run bash "$BATS_TEST_TMPDIR/link.sh"

  [ "${output%% *}" == "$REPO/scripts" ]
}

@test "path_repo_root: folder outside a repository: fails" {
  source "$BATS_TEST_DIRNAME/../lib/path.sh"
  mkdir -p "$BATS_TEST_TMPDIR/plain"

  run path_repo_root "$BATS_TEST_TMPDIR/plain"

  [ "$status" -ne 0 ]
}
