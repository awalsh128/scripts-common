<h1 align="center">Scripts Common</h1>

<p align="center">
  Shared helpers for scripts written in Bash, Python and TypeScript.
</p>

Scripts Common holds the helper code that scripts across my repos would otherwise copy from one another, one
folder per language. It is not tied to GitHub, VS Code or any one machine, so other repos such as
[GitHub Dev Powerpack](https://github.com/awalsh128/gh-dev-powerpack) and my dotfiles use it, not the other way
round.

- 🐚 **Bash**: sourced modules layered on [bash-commons](https://github.com/gruntwork-io/bash-commons).
- 🐍 **Python**: a package installable with pip.
- 🟦 **TypeScript**: an npm package.

> [!NOTE]
> The packages are scaffolds and are not yet published to npm or PyPI.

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

For Bash, copy the modules you need from `bash/lib/` into your repo and source them from the script's own
location.
