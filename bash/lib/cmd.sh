#!/usr/bin/env bash
# Checks for commands on PATH.

[[ -n "${_SCRIPTS_COMMON_CMD:-}" ]] && return 0
readonly _SCRIPTS_COMMON_CMD=1

# shellcheck source=console.sh
source "$(dirname "${BASH_SOURCE[0]}")/console.sh"

# Succeeds when the command exists.
function cmd_exists {
  command -v "$1" >/dev/null 2>&1
}

# Exits with an error when the command does not exist.
function cmd_require {
  cmd_exists "$1" || console_die "Required command not found: $1"
}
