#!/usr/bin/env bash
# Keeps a local checkout of a git repository at a given ref.

[[ -n "${_SCRIPTS_COMMON_GIT:-}" ]] && return 0
readonly _SCRIPTS_COMMON_GIT=1

# shellcheck source=console.sh
source "$(dirname "${BASH_SOURCE[0]}")/console.sh"

# Clones a repo into a directory if it is missing, then checks out a branch, tag or commit (detached).
# Re-running moves an existing checkout to the ref's current commit. Usage: git_sync_repo <dir> <url> <ref>
function git_sync_repo {
  local -r dir="$1" url="$2" ref="$3"
  if [[ ! -d "$dir/.git" ]]; then
    console_info "Cloning $url into $dir"
    mkdir -p "$(dirname "$dir")"
    git clone --quiet "$url" "$dir"
  fi
  if [[ "$(git -C "$dir" rev-parse HEAD)" != "$ref" ]]; then
    git -C "$dir" fetch --quiet origin "$ref"
    git -C "$dir" checkout --quiet --force --detach FETCH_HEAD
  fi
}
