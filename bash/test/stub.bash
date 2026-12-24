#!/usr/bin/env bash
# Fake commands on PATH, for tests of modules that call system tools such as sudo, apt-get and systemctl.
# Load with `load stub` and call stub_init in setup.

# Puts an empty stub folder first on PATH and starts an empty call log at $STUB_CALLS.
stub_init() {
  STUB_BIN="$BATS_TEST_TMPDIR/stub-bin"
  export STUB_CALLS="$BATS_TEST_TMPDIR/stub-calls"
  mkdir -p "$STUB_BIN"
  : >"$STUB_CALLS"
  PATH="$STUB_BIN:$PATH"
}

# Creates a fake command whose Bash body is read from stdin. Usage: stub_command <name> <<'BODY'
stub_command() {
  {
    echo '#!/usr/bin/env bash'
    cat
  } >"$STUB_BIN/$1"
  chmod +x "$STUB_BIN/$1"
}

# Creates fake commands that succeed and append "<name> <args>" to the call log. Usage: stub_recorder <name>...
stub_recorder() {
  local name
  for name in "$@"; do
    stub_command "$name" <<<"echo \"$name \$*\" >>\"\$STUB_CALLS\""
  done
}

# Creates a fake sudo that runs the command as the current user, so no test needs root.
stub_sudo() {
  stub_command sudo <<<'exec "$@"'
}

# Prints the call log.
stub_calls() {
  cat "$STUB_CALLS"
}
