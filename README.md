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

Commit that folder. Then load the modules with one line at the top of your script, and call their functions:

```bash
#!/usr/bin/env bash
set -o errexit -o nounset -o pipefail

# shellcheck source=lib/scripts-common/all.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/lib/scripts-common/all.sh"

cmd_require curl
apt_ensure_pkg jq
console_info "jq is installed"
```

The path is relative to the script's own file, not the folder it is run from, so it keeps working when the
script is run from anywhere, sourced by another script, or reached through a symlink (`readlink -f` follows
it). Change `lib/scripts-common` to wherever the folder sits relative to the script, for example
`../lib/scripts-common` for a script in `scripts/`.

If you want a clear message when the folder is missing, use two lines instead:

```bash
SCRIPTS_COMMON="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/lib/scripts-common"
source "$SCRIPTS_COMMON/all.sh" || { echo "scripts-common not found in $SCRIPTS_COMMON" >&2; exit 1; }
```

Source `all.sh` for every module, or only the ones you use (`source "$SCRIPTS_COMMON/apt.sh"`). Each module
sources the modules it depends on, and sourcing a module twice is safe. `readlink -f` needs GNU coreutils or
macOS 12.3 or later.

## Updating

The copy carries its own updater. Run it to move to the latest
[release](https://github.com/awalsh128/scripts-common/releases), or `main` while there is none:

```bash
lib/scripts-common/update.sh
lib/scripts-common/update.sh --ref v1.2.0   # a tag, branch or commit
```

It replaces the whole folder, so keep your own files out of it, and writes `VERSION` with the ref and commit
it installed. Review the change with `git diff` and commit it.

Releases are tagged `vX.Y.Z` from `main` by [semantic-release](https://semantic-release.gitbook.io/) once CI
passes, using [Conventional Commits](https://www.conventionalcommits.org/): `fix:` makes a patch release,
`feat:` a minor one, and a `BREAKING CHANGE:` footer a major one, which a maintainer confirms by hand.

## Bash modules

Each function is prefixed with its module's name, following the bash-commons convention.

| Module       | Functions                                                                                      |
| ------------ | ---------------------------------------------------------------------------------------------- |
| `console.sh` | `console_info`, `console_note`, `console_error`, `console_die` (exits with `DIE_STATUS`), `console_h1`, `console_h2`, `console_step`, `console_manual` |
| `cmd.sh`     | `cmd_exists`, `cmd_require` (with an optional hint), `cmd_first_of`                            |
| `path.sh`    | `path_script_dir`, `path_repo_root`                                                            |
| `user.sh`    | `user_run_root`, `user_run_as`, `user_resolve_target` (sets `USER_TARGET`, `USER_TARGET_HOME`), `user_run_as_target`, `user_ensure_group` |
| `tempdir.sh` | `tempdir_make`, `tempdir_make_file` (both removed on exit)                                     |
| `file.sh`    | `file_write_root`, `file_write_user`                                                           |
| `dryrun.sh`  | `dryrun_enabled`, `dryrun_run` (prints only when `DRY_RUN` is `1` or `true`)                   |
| `prompt.sh`  | `prompt_confirm`, `prompt_typed`, `prompt_pause` (safe defaults without a terminal)            |
| `retry.sh`   | `retry_until`                                                                                  |
| `usage.sh`   | `usage_from_header`                                                                            |
| `apt.sh`     | `apt_update_once`, `apt_ensure_pkg`                                                            |
| `systemd.sh` | `systemd_ensure_started`                                                                       |
| `snap.sh`    | `snap_ensure`                                                                                  |
| `git.sh`     | `git_sync_repo`, `git_current_branch`, `git_require_clean`, `git_require_branch`               |
| `gh.sh`      | `gh_current_repo`, `gh_default_branch`                                                         |
| `docker.sh`  | `docker_ensure`, `docker_recreate_container`                                                   |

Colour output follows [`NO_COLOR`](https://no-color.org) and is used only when the stream is a terminal.

The `apt`, `systemd`, `snap` and `docker` modules target Debian and Ubuntu. Each function's comment in its
module says what it does and what it takes.

## Testing

The Bash modules have [Bats](https://bats-core.readthedocs.io/) tests in `bash/test`:

```bash
bats bash/test
```

## Python and TypeScript

Until the packages are published, install them from a clone:

```bash
git clone https://github.com/awalsh128/scripts-common.git
pip install ./scripts-common/python
npm install ./scripts-common/typescript
```
