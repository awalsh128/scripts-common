#!/usr/bin/env bats
# Tests for download.sh. A stub curl stands in for the network: it writes $SERVED_FILE to the --output path,
# or fails when that file is missing, and records its arguments.

load stub

# The SHA-256 of BODY.
readonly BODY="hello"
readonly BODY_SHA256="2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824"
readonly OTHER_SHA256="0000000000000000000000000000000000000000000000000000000000000000"
readonly URL="https://example.com/install.sh"

setup() {
  source "$BATS_TEST_DIRNAME/../lib/download.sh"
  stub_init
  export SERVED_FILE="$BATS_TEST_TMPDIR/served"
  printf '%s' "$BODY" >"$SERVED_FILE"
  DESTINATION="$BATS_TEST_TMPDIR/downloaded"
  stub_command curl <<'STUB'
echo "curl $*" >>"$STUB_CALLS"
while [[ $# -gt 0 ]]; do
  [[ "$1" == "--output" ]] && output="$2"
  shift
done
[[ -f "$SERVED_FILE" ]] || exit 22
cp "$SERVED_FILE" "$output"
STUB
}

@test "download_file: server answers: writes the body to the destination" {
  run download_file "$URL" "$DESTINATION"

  [ "$status" -eq 0 ]
  [ "$(cat "$DESTINATION")" == "$BODY" ]
}

@test "download_file: any URL: tells curl to allow only HTTPS, redirects included" {
  run download_file "$URL" "$DESTINATION"

  [[ "$(stub_calls)" == *"--proto =https --proto-redir =https"* ]]
}

@test "download_file: curl fails: fails and leaves no file" {
  rm "$SERVED_FILE"

  run download_file "$URL" "$DESTINATION"

  [ "$status" -eq 1 ]
  [[ "$output" == *"Download failed: $URL" ]]
  [ ! -e "$DESTINATION" ]
}

@test "download_file: body one byte under the limit: keeps the file" {
  DOWNLOAD_MAX_BYTES=$((${#BODY} + 1))

  run download_file "$URL" "$DESTINATION"

  [ "$status" -eq 0 ]
}

@test "download_file: body exactly at the limit: keeps the file" {
  DOWNLOAD_MAX_BYTES=${#BODY}

  run download_file "$URL" "$DESTINATION"

  [ "$status" -eq 0 ]
  [ -f "$DESTINATION" ]
}

@test "download_file: body one byte over the limit: fails and leaves no file" {
  DOWNLOAD_MAX_BYTES=$((${#BODY} - 1))

  run download_file "$URL" "$DESTINATION"

  [ "$status" -eq 1 ]
  [[ "$output" == *"over the $DOWNLOAD_MAX_BYTES byte limit"* ]]
  [ ! -e "$DESTINATION" ]
}

@test "download_sha256: any file: prints its hash in lower-case hex" {
  run download_sha256 "$SERVED_FILE"

  [ "$status" -eq 0 ]
  [ "$output" == "$BODY_SHA256" ]
}

@test "download_verify_sha256: hash matches: succeeds silently" {
  run download_verify_sha256 "$SERVED_FILE" "$BODY_SHA256"

  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "download_verify_sha256: hash given in upper case: succeeds" {
  run download_verify_sha256 "$SERVED_FILE" "${BODY_SHA256^^}"

  [ "$status" -eq 0 ]
}

@test "download_verify_sha256: hash differs: fails and names both hashes" {
  run download_verify_sha256 "$SERVED_FILE" "$OTHER_SHA256"

  [ "$status" -eq 1 ]
  [[ "$output" == *"expected $OTHER_SHA256, got $BODY_SHA256" ]]
}

@test "download_verified: hash matches: keeps the file" {
  run download_verified "$URL" "$DESTINATION" "$BODY_SHA256"

  [ "$status" -eq 0 ]
  [ "$(cat "$DESTINATION")" == "$BODY" ]
}

@test "download_verified: hash differs: fails and removes the file" {
  run download_verified "$URL" "$DESTINATION" "$OTHER_SHA256"

  [ "$status" -eq 1 ]
  [ ! -e "$DESTINATION" ]
}

@test "download_verified: hash is not 64 hex characters: fails without downloading" {
  run download_verified "$URL" "$DESTINATION" "abc123"

  [ "$status" -eq 1 ]
  [ -z "$(stub_calls)" ]
}
