<h1 align="center">Scripts Common</h1>

<p align="center">
  Shared helpers for scripts written in Bash, Python and TypeScript.
</p>

Scripts Common holds the helper code that scripts across my repos would otherwise copy from one another, one
folder per language. It is not tied to GitHub, VS Code or any one machine, so other repos such as
[GitHub Dev Powerpack](https://github.com/awalsh128/gh-dev-powerpack) and my dotfiles use it, not the other way
round.

- 🐚 **Bash**: sourced modules for console output, sudo, APT, systemd, snap, git and Docker, alongside
  [bash-commons](https://github.com/gruntwork-io/bash-commons).
- 🐍 **Python**: a package installable with pip.
- 🟦 **TypeScript**: an npm package.

> [!NOTE]
> The Python and TypeScript packages are empty scaffolds and are not yet published to npm or PyPI.

## Layout

| Folder        | What it holds                                         | How a repo uses it                   |
| ------------- | ----------------------------------------------------- | ------------------------------------ |
| `bash/lib/`   | Sourced modules, one concern per file, named for it   | Copy the files in and `source` them  |
| `python/`     | The `scripts_common` package (`pyproject.toml`)       | `pip install` from the `python` path |
| `typescript/` | The `@awalsh128/scripts-common` package               | `npm install` from the `typescript` path |

## Quick Start

Until the packages are published, install from a clone:

```bash
git clone https://github.com/awalsh128/scripts-common.git
pip install ./scripts-common/python
npm install ./scripts-common/typescript
```

For Bash, copy `bash/lib/` into your repo (modules source their own dependencies from the same folder), then
source the modules you need from the script's own location:

```bash
LIB_DIR="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/lib/scripts-common"
source "$LIB_DIR/apt.sh"

apt_ensure_pkg jq
console_info "jq is installed"
```

Each function is prefixed with its module's name, following the bash-commons convention, and each module
can be sourced more than once safely.
