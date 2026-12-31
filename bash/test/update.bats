#!/usr/bin/env bats
# Tests for update.sh, run as a script or piped into bash. A stub curl stands in for GitHub: it serves the
# latest release tag, the commit of one known ref, and an archive built in setup.

load stub

readonly COMMIT="0123456789abcdef0123456789abcdef01234567"
readonly OLD_COMMIT="89abcdef0123456789abcdef0123456789abcdef"

setup() {
  UPDATE="$BATS_TEST_DIRNAME/../lib/update.sh"
  DEST="$BATS_TEST_TMPDIR/project/lib/scripts-common"
  stub_init
  export LATEST_TAG="v1.2.3" KNOWN_REF="v1.2.3" KNOWN_COMMIT="$COMMIT" RELEASE_CURL_STATUS=""
  export ARCHIVE="$BATS_TEST_TMPDIR/archive.tar.gz"
  mkdir -p "$BATS_TEST_TMPDIR/scripts-common-src/bash/lib"
  echo "# new" >"$BATS_TEST_TMPDIR/scripts-common-src/bash/lib/all.sh"
  tar -czf "$ARCHIVE" -C "$BATS_TEST_TMPDIR" scripts-common-src
  stub_command curl <<'BODY'
url="${!#}"
case "$url" in
*/releases/latest)
  [[ -z "$RELEASE_CURL_STATUS" ]] || exit "$RELEASE_CURL_STATUS"
  [[ -n "$LATEST_TAG" ]] || exit 22
  printf '{\n  "tag_name": "%s",\n  "name": "release"\n}\n' "$LATEST_TAG"
  ;;
*/commits/*)
  [[ "${url##*/}" == "$KNOWN_REF" ]] || exit 22
  printf '%s' "$KNOWN_COMMIT"
  ;;
*/tar.gz/*)
  [[ -f "$ARCHIVE" ]] || exit 22
  cat "$ARCHIVE"
  ;;
esac
BODY
}

# Fills the destination with an older copy.
install_old_copy() {
  mkdir -p "$DEST"
  echo "# old" >"$DEST/all.sh"
  echo "# removed upstream" >"$DEST/stale.sh"
}

# Creates an empty git repo at $REPO_ROOT with the given folders, and moves into it.
make_repo() {
  mkdir -p "$BATS_TEST_TMPDIR/repo"
  REPO_ROOT="$(cd "$BATS_TEST_TMPDIR/repo" && pwd -P)"
  git init -q "$REPO_ROOT"
  cd "$REPO_ROOT" || return
  [ $# -eq 0 ] || mkdir -p "$@"
}

# Fills a folder with a copy as update.sh leaves it. Usage: make_vendored_copy <dir> <commit>
make_vendored_copy() {
  mkdir -p "$1"
  echo "# old" >"$1/all.sh"
  cp "$UPDATE" "$1/update.sh"
  printf 'ref=v1.0.0\ncommit=%s\n' "$2" >"$1/VERSION"
}

@test "update.sh: no --ref, a release exists: installs the latest release and records it in VERSION" {
  run bash "$UPDATE" --dest "$DEST"

  [ "$status" -eq 0 ]
  [ "$(cat "$DEST/all.sh")" == "# new" ]
  [ "$(cat "$DEST/VERSION")" == $'ref=v1.2.3\ncommit='"$COMMIT" ]
}

@test "update.sh: no --ref, no release yet: installs main" {
  LATEST_TAG="" KNOWN_REF="main"

  run bash "$UPDATE" --dest "$DEST"

  [ "$status" -eq 0 ]
  [ "$(head -n 1 "$DEST/VERSION")" == "ref=main" ]
}

@test "update.sh: --ref given: installs that ref, not the latest release" {
  KNOWN_REF="feature-branch"

  run bash "$UPDATE" --dest "$DEST" --ref feature-branch

  [ "$status" -eq 0 ]
  [ "$(head -n 1 "$DEST/VERSION")" == "ref=feature-branch" ]
}

@test "update.sh: destination holds an older copy: replaces the whole folder" {
  install_old_copy

  run bash "$UPDATE" --dest "$DEST"

  [ "$status" -eq 0 ]
  [ "$(cat "$DEST/all.sh")" == "# new" ]
  [ ! -e "$DEST/stale.sh" ]
}

@test "update.sh: no --dest, run from a file: updates the folder the script is in" {
  install_old_copy
  cp "$UPDATE" "$DEST/update.sh"

  run bash "$DEST/update.sh"

  [ "$status" -eq 0 ]
  [ "$(cat "$DEST/all.sh")" == "# new" ]
}

@test "update.sh: piped, repo has one scripts folder: installs into its lib/scripts-common" {
  local folder
  for folder in scripts tools bin; do
    rm -rf "$BATS_TEST_TMPDIR/repo"
    make_repo "$folder" src
    cd src

    run bash -s <"$UPDATE"

    [ "$status" -eq 0 ]
    [ "$(cat "$REPO_ROOT/$folder/lib/scripts-common/all.sh")" == "# new" ]
  done
}

@test "update.sh: piped, repo has no scripts folder: fails naming --dest and changes nothing" {
  make_repo src

  run bash -s <"$UPDATE"

  [ "$status" -eq 1 ]
  [[ "$output" == *"Found no scripts/, tools/ or bin/"*"--dest <scripts folder>/lib/scripts-common"* ]]
  [ -z "$(git status --porcelain)" ]
}

@test "update.sh: piped, repo has several scripts folders: fails naming them and changes nothing" {
  make_repo scripts bin

  run bash -s <"$UPDATE"

  [ "$status" -eq 1 ]
  [[ "$output" == *": scripts bin. "*"--dest '$REPO_ROOT/scripts/lib/scripts-common'"* ]]
  [ -z "$(git status --porcelain)" ]
}

@test "update.sh: piped, outside a git repo: fails asking for --dest" {
  export GIT_CEILING_DIRECTORIES="$BATS_TEST_TMPDIR"
  mkdir "$BATS_TEST_TMPDIR/plain"
  cd "$BATS_TEST_TMPDIR/plain"

  run bash -s <"$UPDATE"

  [ "$status" -eq 1 ]
  [[ "$output" == *"Not in a git repo"*"Pass --dest"* ]]
}

@test "update.sh: piped, repo already has a copy elsewhere: updates that copy" {
  make_repo scripts
  make_vendored_copy "home/my bin/lib/scripts-common" "$OLD_COMMIT"

  run bash -s <"$UPDATE"

  [ "$status" -eq 0 ]
  [ "$(cat "home/my bin/lib/scripts-common/all.sh")" == "# new" ]
  [ ! -e scripts/lib ]
}

@test "update.sh: piped, repo has several copies: fails naming them and leaves both" {
  make_repo scripts
  make_vendored_copy one/scripts-common "$OLD_COMMIT"
  make_vendored_copy two/scripts-common "$OLD_COMMIT"

  run bash -s <"$UPDATE"

  [ "$status" -eq 1 ]
  [[ "$output" == *"$REPO_ROOT/one/scripts-common"*"$REPO_ROOT/two/scripts-common"* ]]
  [ "$(cat one/scripts-common/all.sh two/scripts-common/all.sh)" == $'# old\n# old' ]
  [ ! -e scripts/lib ]
}

@test "update.sh: piped, the folder holds files that are not a copy: fails and leaves them" {
  make_repo scripts/lib/scripts-common
  echo "mine" >scripts/lib/scripts-common/own.sh

  run bash -s <"$UPDATE"

  [ "$status" -eq 1 ]
  [[ "$output" == *"is not an installed copy"* ]]
  [ "$(cat scripts/lib/scripts-common/own.sh)" == "mine" ]
}

@test "update.sh: --dest given, git not installed: installs" {
  stub_command git <<<'exit 127'

  run bash -s -- --dest "$DEST" <"$UPDATE"

  [ "$status" -eq 0 ]
  [ "$(cat "$DEST/all.sh")" == "# new" ]
}

@test "update.sh: first install: prints lines that load the modules and the folder to exclude" {
  make_repo scripts

  run bash -s <"$UPDATE"

  [ "$status" -eq 0 ]
  [[ "$output" == *"# shellcheck source=lib/scripts-common/all.sh"* ]]
  [ "${lines[${#lines[@]} - 1]}" == "  scripts/lib/scripts-common/" ]
  echo 'echo "modules loaded"' >scripts/lib/scripts-common/all.sh
  grep '^ *source ' <<<"$output" >scripts/task.sh
  [ "$(bash scripts/task.sh)" == "modules loaded" ]
}

@test "update.sh: update of an existing copy: prints only the installed line" {
  make_vendored_copy "$DEST" "$OLD_COMMIT"

  run bash "$DEST/update.sh"

  [ "$status" -eq 0 ]
  [ "$output" == "update.sh: installed awalsh128/scripts-common v1.2.3 (0123456) into $DEST" ]
}

@test "update.sh: --check, copy has the latest commit: says current and exits 0" {
  make_vendored_copy "$DEST" "$COMMIT"

  run bash "$DEST/update.sh" --check

  [ "$status" -eq 0 ]
  [[ "$output" == *"is current with awalsh128/scripts-common v1.2.3 (0123456)" ]]
}

@test "update.sh: --check, copy has another commit: says behind, exits 3 and installs nothing" {
  make_vendored_copy "$DEST" "$OLD_COMMIT"

  run bash "$DEST/update.sh" --check

  [ "$status" -eq 3 ]
  [[ "$output" == *"is behind: it has 89abcde, and awalsh128/scripts-common v1.2.3 is 0123456" ]]
  [ "$(cat "$DEST/all.sh")" == "# old" ]
}

@test "update.sh: --check with --ref: compares with that ref" {
  KNOWN_REF="feature-branch"
  make_vendored_copy "$DEST" "$COMMIT"

  run bash "$DEST/update.sh" --check --ref feature-branch

  [ "$status" -eq 0 ]
  [[ "$output" == *"is current with awalsh128/scripts-common feature-branch"* ]]
}

@test "update.sh: --check, no VERSION: exits 1" {
  install_old_copy

  run bash "$UPDATE" --check --dest "$DEST"

  [ "$status" -eq 1 ]
  [[ "$output" == *"No installed commit is recorded in $DEST/VERSION." ]]
}

@test "update.sh: --check, GitHub unreachable: exits 1 instead of comparing with main" {
  KNOWN_REF="main" RELEASE_CURL_STATUS=6
  make_vendored_copy "$DEST" "$COMMIT"

  run bash "$DEST/update.sh" --check

  [ "$status" -eq 1 ]
  [[ "$output" == *"Could not reach GitHub"* ]]
}

@test "update.sh: ref unknown: fails and leaves the old copy" {
  install_old_copy

  run bash "$UPDATE" --dest "$DEST" --ref no-such-ref

  [ "$status" -eq 1 ]
  [[ "$output" == *"Could not resolve ref 'no-such-ref'"* ]]
  [ "$(cat "$DEST/all.sh")" == "# old" ]
}

@test "update.sh: download fails: fails, leaves the old copy and no staging folder" {
  install_old_copy
  rm "$ARCHIVE"

  run bash "$UPDATE" --dest "$DEST"

  [ "$status" -eq 1 ]
  [ "$(cat "$DEST/all.sh")" == "# old" ]
  [ "$(ls -A "$(dirname "$DEST")")" == "scripts-common" ]
}

@test "update.sh: unknown option: prints usage and exits 2" {
  run bash "$UPDATE" --bogus

  [ "$status" -eq 2 ]
  [[ "$output" == "Usage: update.sh"* ]]
}

@test "update.sh: --help: prints usage and exits 0" {
  run bash "$UPDATE" --help

  [ "$status" -eq 0 ]
  [[ "$output" == "Usage: update.sh"* ]]
}
