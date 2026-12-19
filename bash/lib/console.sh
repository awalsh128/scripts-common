#!/usr/bin/env bash
# Coloured, timestamped messages and section headings for interactive scripts.
# Errors go to stderr; everything else to stdout.

[[ -n "${_SCRIPTS_COMMON_CONSOLE:-}" ]] && return 0
readonly _SCRIPTS_COMMON_CONSOLE=1

readonly _CONSOLE_GREEN='\033[0;32m'
readonly _CONSOLE_BLUE='\033[0;34m'
readonly _CONSOLE_CYAN='\033[0;36m'
readonly _CONSOLE_YELLOW='\033[1;33m'
readonly _CONSOLE_RED='\033[0;31m'
readonly _CONSOLE_RESET='\033[0m'

function console_info {
  echo -e "${_CONSOLE_GREEN}[$(date +%H:%M:%S)] $*${_CONSOLE_RESET}"
}

# Prints something the reader should notice but that is not an error.
function console_note {
  echo -e "${_CONSOLE_YELLOW}[$(date +%H:%M:%S)] $*${_CONSOLE_RESET}"
}

function console_error {
  echo -e "${_CONSOLE_RED}[$(date +%H:%M:%S)] $*${_CONSOLE_RESET}" >&2
}

# Prints an error and exits with DIE_STATUS (default 1).
function console_die {
  console_error "$*"
  exit "${DIE_STATUS:-1}"
}

# Prints a top-level heading.
function console_h1 {
  echo -e "${_CONSOLE_BLUE}=================================================${_CONSOLE_RESET}"
  echo -e "${_CONSOLE_BLUE}  ${1}${_CONSOLE_RESET}"
  echo -e "${_CONSOLE_BLUE}=================================================${_CONSOLE_RESET}\n"
}

# Prints a second-level heading.
function console_h2 {
  echo ""
  echo -e "${_CONSOLE_CYAN}${1}${_CONSOLE_RESET}"
  echo -e "${_CONSOLE_CYAN}-------------------------------------------------${_CONSOLE_RESET}\n"
}
