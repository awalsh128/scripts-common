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

- 🐚 **Bash**: sourced modules for console output, sudo, checked downloads, APT, systemd, snap, git and Docker, alongside
  [bash-commons](https://github.com/gruntwork-io/bash-commons).
- 🔄 **Self-updating copy**: a repo keeps its own copy of the Bash modules and updates it with one command.
- 🐍 **Python**: child processes, git and gh calls, Markdown section rewriting and an HTTP fetch helper, standard
  library only.
- 🟦 **TypeScript**: child processes, git and gh calls, GitHub Actions pins, JSON files, prompts and status logging
  for Node scripts.

> [!NOTE]
> The TypeScript package is published to npm with each release. The Python package is not on PyPI; it installs
> from GitHub.

## Quick Start (Bash)

From anywhere in your git repo, install the modules:

```bash
curl -fsSL https://raw.githubusercontent.com/awalsh128/scripts-common/main/bash/lib/update.sh | bash
```

They go into `lib/scripts-common` inside the repo's own scripts folder, whichever one of `scripts/`, `tools/` or
`bin/` it has at its root:

```
scripts/
  build.sh               your scripts
  dev/lint.sh
  lib/
    release.sh           helpers your scripts share
    scripts-common/      the installed copy, replaced whole by each update
```

Keep your own shared helpers beside the copy in `lib/`, never inside `scripts-common/`. If the repo already has a
copy, that one is updated wherever it is. If it has none or several of the three folders, nothing is installed and
the message says what was found. Pass `--dest` then, or for any other layout. With `--dest` the installer needs only
curl and tar, not git:

```bash
curl -fsSL https://raw.githubusercontent.com/awalsh128/scripts-common/main/bash/lib/update.sh |
  bash -s -- --dest home/bin/lib/scripts-common
```

Commit the folder, and exclude it from your formatters and linters. Then load the modules with one line at the top
of your script, which the first install prints for you, and call their functions:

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
it). A script in a nested folder such as `scripts/dev/` goes up one level first:

```bash
# shellcheck source=../lib/scripts-common/all.sh
source "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../lib/scripts-common/all.sh"
```

ShellCheck resolves those `source=` paths from the script's folder when `.shellcheckrc` has
`source-path=SCRIPTDIR`.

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
scripts/lib/scripts-common/update.sh
scripts/lib/scripts-common/update.sh --ref v1.2.0   # a tag, branch or commit
```

It replaces the whole folder, so keep your own files out of it, and writes `VERSION` with the ref and commit
it installed. Review the change with `git diff` and commit it.

To see whether there is anything to update, without installing it, add `--check`. It compares the commit in
`VERSION` with the one an update would install, from the latest release or from `--ref`:

```bash
scripts/lib/scripts-common/update.sh --check
```

| Exit status | Meaning                                                                                     |
| ----------- | ------------------------------------------------------------------------------------------- |
| 0           | Current: the commits match                                                                  |
| 3           | Behind: the commits differ, so an update would change the copy                              |
| 1 or other  | Could not tell, for example no network or no `VERSION` file (2 means the options are wrong) |

Releases are tagged `vX.Y.Z` from `main` by [semantic-release](https://semantic-release.gitbook.io/) once CI
passes, using [Conventional Commits](https://www.conventionalcommits.org/): `fix:` makes a patch release,
`feat:` a minor one, and a `BREAKING CHANGE:` footer a major one, which a maintainer confirms by hand.

## Bash modules

Each function is prefixed with its module's name, following the bash-commons convention.

| Module        | Functions                                                                                                                                              |
| ------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `console.sh`  | `console_info`, `console_note`, `console_error`, `console_die` (exits with `DIE_STATUS`), `console_h1`, `console_h2`, `console_step`, `console_manual` |
| `cmd.sh`      | `cmd_exists`, `cmd_require` (with an optional hint), `cmd_first_of`                                                                                    |
| `path.sh`     | `path_script_dir`, `path_repo_root`                                                                                                                    |
| `user.sh`     | `user_run_root`, `user_run_as`, `user_resolve_target` (sets `USER_TARGET`, `USER_TARGET_HOME`), `user_run_as_target`, `user_ensure_group`              |
| `tempdir.sh`  | `tempdir_make`, `tempdir_make_file` (both removed on exit)                                                                                             |
| `file.sh`     | `file_write_root`, `file_write_user`                                                                                                                   |
| `dryrun.sh`   | `dryrun_enabled`, `dryrun_run` (prints only when `DRY_RUN` is `1` or `true`)                                                                           |
| `prompt.sh`   | `prompt_confirm`, `prompt_typed`, `prompt_pause` (safe defaults without a terminal)                                                                    |
| `retry.sh`    | `retry_until`                                                                                                                                          |
| `usage.sh`    | `usage_from_header`                                                                                                                                    |
| `download.sh` | `download_file` (HTTPS only, size and time limits), `download_sha256`, `download_verify_sha256`, `download_verified`                                   |
| `apt.sh`      | `apt_update_once`, `apt_ensure_pkg`                                                                                                                    |
| `systemd.sh`  | `systemd_ensure_started`                                                                                                                               |
| `snap.sh`     | `snap_ensure`                                                                                                                                          |
| `git.sh`      | `git_sync_repo`, `git_current_branch`, `git_require_clean`, `git_require_branch`                                                                       |
| `gh.sh`       | `gh_current_repo`, `gh_default_branch`, `gh_latest_release_tag` (needs only curl, 20 second timeout)                                                   |
| `docker.sh`   | `docker_ensure`, `docker_recreate_container`                                                                                                           |

Colour output follows [`NO_COLOR`](https://no-color.org) and is used only when the stream is a terminal.

The `apt`, `systemd`, `snap` and `docker` modules target Debian and Ubuntu. Each function's comment in its
module says what it does and what it takes.

## TypeScript

`@awalsh128/scripts-common` is an ES module for Node 22.13 or later, compiled to JavaScript with type
declarations, so it works from plain `node`, from `--experimental-strip-types` scripts, and from CommonJS
through `require`.

| Export                                                       | What it does                                                                                         |
| ------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------- |
| `run`, `tryRun`, `runInherit`                                | Run a command without a shell: trimmed stdout, a status result, or live output                       |
| `RunError`                                                   | Thrown on failure, with the command line, stderr and exit status                                     |
| `commandExists`                                              | Whether a command is on PATH, by the platform's rules                                                |
| `git`, `tryGit`, `latestTag`                                 | git output, or the highest `v*` tag on a ref compared as semver                                      |
| `isCommitSha`, `remoteTags`, `remoteRefCommit`               | Tags and refs of a remote with their commits, read without cloning                                   |
| `gh`, `ghJson`                                               | GitHub CLI output, or its JSON as `unknown` for the caller to narrow                                 |
| `parseActionRef`, `actionCommit`, `actionVersion`            | A workflow's `uses:` reference, the commit it points to, and the version tag for a SHA pin's comment |
| `readJsonFile`, `writeJsonFile`                              | JSON files: read as `unknown`, written with two-space indent and a trailing newline                  |
| `confirm`                                                    | A yes/no prompt that takes its default when the input is not a terminal                              |
| `log.info`, `log.ok`, `log.warn`, `log.error`, `log.runMain` | Labelled status lines, and a main wrapper that exits 1 with the error message                        |

```ts
import { git, latestTag, log } from "@awalsh128/scripts-common";

await log.runMain(() => {
  const tag = latestTag("origin/main", /^v\d+\.\d+\.\d+$/) ?? "none";
  log.info(`Latest release: ${tag}, HEAD: ${git(["rev-parse", "--short", "HEAD"])}`);
});
```

Versions are compared with [semver](https://www.npmjs.com/package/semver), which the package depends on; import it
directly to parse or compare versions yourself.

## Python

`scripts_common` needs Python 3.12 or later and only the standard library.

| Module                    | What it does                                                                                              |
| ------------------------- | --------------------------------------------------------------------------------------------------------- |
| `scripts_common.proc`     | `run`: a command's stripped stdout, without a shell; raises `RunError` with the command line and stderr   |
| `scripts_common.git`      | `git`: git output, in a given repository                                                                  |
| `scripts_common.gh`       | `gh`, `gh_api`: GitHub CLI output, or an API response as parsed JSON, with a JSON body and pagination     |
| `scripts_common.sections` | `replace_between`, `update_between`, `write_if_changed`: rewrite a generated section between marker lines |
| `scripts_common.web`      | `fetch`: urllib with a User-Agent, timeout, bearer token, JSON body and size cap; raises `FetchError`     |

```python
from pathlib import Path
from scripts_common.sections import update_between

if update_between(Path("README.md"), "<!-- list:start -->", "<!-- list:end -->", "- item"):
    print("README.md updated")
```

## Installing the TypeScript and Python packages

The TypeScript package is on [npm](https://www.npmjs.com/package/@awalsh128/scripts-common), published with
[provenance](https://docs.npmjs.com/generating-provenance-statements) by the release workflow:

```bash
npm install @awalsh128/scripts-common
```

Python is not on PyPI, so it installs straight from GitHub. For repeatable installs, pin a release by adding
`@vX.Y.Z` after `scripts-common.git`:

```bash
pip install "scripts-common @ git+https://github.com/awalsh128/scripts-common.git#subdirectory=python"
```

## Testing

```bash
bats bash/test
(cd typescript && npm ci && npm test && npm run lint)
(cd python && PYTHONPATH=src python3 -m unittest discover -s tests)
```
