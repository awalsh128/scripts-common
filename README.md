<h1 align="center">Scripts Common</h1>

<p align="center">
  Shared helpers for scripts written in Bash, Python and TypeScript.
</p>

<p align="center">
  <a href="https://github.com/awalsh128/scripts-common/actions/workflows/ci.yml"><img src="https://github.com/awalsh128/scripts-common/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
</p>

Scripts Common holds the helper code that scripts across my repos would otherwise copy from one another, one
folder per language. It is not tied to GitHub, VS Code or any one machine, so other repos such as
[GitHub Dev Powerpack](https://github.com/awalsh128/gh-dev-powerpack) and my dotfiles use it, not the other way
round.

- 🐚 **Bash**: sourced modules for console output, sudo, APT, systemd, snap, git and Docker, alongside
  [bash-commons](https://github.com/gruntwork-io/bash-commons).
- 🔄 **Self-updating copy**: a repo keeps its own copy of the Bash modules and updates it with one command.
- 🐍 **Python**: a package installable with pip.
- 🟦 **TypeScript**: an npm package.

> [!NOTE]
> The Python and TypeScript packages are empty scaffolds and are not yet published to npm or PyPI.

## Quick Start (Bash)

Install the modules into your repo, for example under `lib/scripts-common`:

```bash
curl -fsSL https://raw.githubusercontent.com/awalsh128/scripts-common/main/bash/lib/update.sh |
  bash -s -- --dest lib/scripts-common
```

Commit that folder. Then source the modules from your script's own location and call their functions:

```bash
#!/usr/bin/env bash
set -o errexit -o nounset -o pipefail

LIB_DIR="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/lib/scripts-common"
# shellcheck source=lib/scripts-common/all.sh
source "$LIB_DIR/all.sh"

cmd_require curl
apt_ensure_pkg jq
console_info "jq is installed"
```

Source `all.sh` for every module, or source only the ones you use (`source "$LIB_DIR/apt.sh"`). Each module
sources the modules it depends on, and sourcing a module twice is safe.

## Updating

The copy carries its own updater. Run it to move to the latest release, or `main` while there is none:

```bash
lib/scripts-common/update.sh
lib/scripts-common/update.sh --ref v1.2.0   # a tag, branch or commit
```

It replaces the whole folder, so keep your own files out of it, and writes `VERSION` with the ref and commit
it installed. Review the change with `git diff` and commit it.

## Bash modules

Each function is prefixed with its module's name, following the bash-commons convention.

| Module       | Functions                                                                                      |
| ------------ | ---------------------------------------------------------------------------------------------- |
| `console.sh` | `console_info`, `console_note`, `console_error`, `console_die` (exits with `DIE_STATUS`), `console_h1`, `console_h2` |
| `cmd.sh`     | `cmd_exists`, `cmd_require`                                                                    |
| `user.sh`    | `user_run_root`, `user_run_as`, `user_resolve_target` (sets `USER_TARGET`, `USER_TARGET_HOME`), `user_run_as_target`, `user_ensure_group` |
| `tempdir.sh` | `tempdir_make` (removed on exit)                                                               |
| `file.sh`    | `file_write_root`, `file_write_user`                                                           |
| `apt.sh`     | `apt_update_once`, `apt_ensure_pkg`                                                            |
| `systemd.sh` | `systemd_ensure_started`                                                                       |
| `snap.sh`    | `snap_ensure`                                                                                  |
| `git.sh`     | `git_sync_repo`                                                                                |
| `docker.sh`  | `docker_ensure`, `docker_recreate_container`                                                   |

The `apt`, `systemd`, `snap` and `docker` modules target Debian and Ubuntu. Each function's comment in its
module says what it does and what it takes.

## Python and TypeScript

Until the packages are published, install them from a clone:

```bash
git clone https://github.com/awalsh128/scripts-common.git
pip install ./scripts-common/python
npm install ./scripts-common/typescript
```
