#!/usr/bin/env bats
# Tests for file.sh. A stub sudo runs install as the current user, and files are written under the test's
# temp folder.

load stub

setup() {
  source "$BATS_TEST_DIRNAME/../lib/file.sh"
  stub_init
  stub_sudo
  export TMPDIR="$BATS_TEST_TMPDIR/scratch"
  mkdir -p "$TMPDIR"
  TARGET="$BATS_TEST_TMPDIR/etc/app/app.conf"
}

@test "file_write_root: parent folder missing: writes the content with the mode" {
  run file_write_root "$TARGET" 640 "key=value"

  [ "$status" -eq 0 ]
  [ "$(cat "$TARGET")" == "key=value" ]
  [ "$(stat -c %a "$TARGET")" == "640" ]
}

@test "file_write_root: file exists: replaces its content" {
  file_write_root "$TARGET" 644 "old"

  run file_write_root "$TARGET" 644 "new"

  [ "$(cat "$TARGET")" == "new" ]
}

# Regression: the status used to be that of the temp file's removal, so a failed install looked like success.
@test "file_write_root: install fails: returns its status and leaves no temp file" {
  touch "$BATS_TEST_TMPDIR/not-a-folder"

  run file_write_root "$BATS_TEST_TMPDIR/not-a-folder/app.conf" 644 "key=value"

  [ "$status" -ne 0 ]
  [ -z "$(ls -A "$TMPDIR")" ]
}

@test "file_write_user: any user: installs with that user as owner and group" {
  stub_recorder install

  run file_write_user alice "$TARGET" 600 "secret"

  [ "$status" -eq 0 ]
  [[ "$(stub_calls)" == "install -D -o alice -g alice -m 600 "*" $TARGET" ]]
}
