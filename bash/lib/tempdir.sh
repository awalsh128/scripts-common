#!/usr/bin/env bash
# Temporary directories removed when the script exits.

[[ -n "${_SCRIPTS_COMMON_TEMPDIR:-}" ]] && return 0
readonly _SCRIPTS_COMMON_TEMPDIR=1

_tempdir_paths=()

function _tempdir_cleanup {
  local dir
  for dir in "${_tempdir_paths[@]}"; do rm -rf -- "$dir"; done
}

# Creates a temp directory and stores its path in the variable named by $1 (default TMP_DIR). The EXIT trap
# that removes it is chained onto any EXIT trap set earlier instead of replacing it.
function tempdir_make {
  local -r var="${1:-TMP_DIR}"
  local dir
  dir="$(mktemp -d)"
  if [[ ${#_tempdir_paths[@]} -eq 0 ]]; then
    local prev
    prev="$(trap -p EXIT | sed -e "s/^trap -- '\(.*\)' EXIT$/\1/")"
    # shellcheck disable=SC2064
    trap "_tempdir_cleanup${prev:+; $prev}" EXIT
  fi
  _tempdir_paths+=("$dir")
  printf -v "$var" '%s' "$dir"
}
