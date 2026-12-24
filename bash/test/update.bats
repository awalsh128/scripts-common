#!/usr/bin/env bats
# Tests for update.sh, run as a script. A stub curl stands in for GitHub: it serves the latest release tag,
# the commit of one known ref, and an archive built in setup.

load stub

readonly COMMIT="0123456789abcdef0123456789abcdef01234567"

setup() {
  UPDATE="$BATS_TEST_DIRNAME/../lib/update.sh"
  DEST="$BATS_TEST_TMPDIR/project/lib/scripts-common"
  stub_init
  export LATEST_TAG="v1.2.3" KNOWN_REF="v1.2.3" KNOWN_COMMIT="$COMMIT"
  export ARCHIVE="$BATS_TEST_TMPDIR/archive.tar.gz"
  mkdir -p "$BATS_TEST_TMPDIR/scripts-common-src/bash/lib"
  echo "# new" >"$BATS_TEST_TMPDIR/scripts-common-src/bash/lib/all.sh"
  tar -czf "$ARCHIVE" -C "$BATS_TEST_TMPDIR" scripts-common-src
  stub_command curl <<'BODY'
url="${!#}"
case "$url" in
*/releases/latest)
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

@test "update.sh: no --dest, piped into bash: fails asking for --dest" {
  run bash -s <"$UPDATE"

  [ "$status" -eq 1 ]
  [[ "$output" == *"Pass --dest when running from a pipe." ]]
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
