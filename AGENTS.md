# scripts-common

Helpers that scripts in other repos share, as three independent packages: `bash/`, `typescript/` and
`python/`. `README.md` lists every helper and is what consumers and their agents read to find one.

## Commands

Run the checks for the language you touched. CI (`.github/workflows/ci.yml`) runs the same ones.

| Language   | Run from      | Check                                                                            |
| ---------- | ------------- | -------------------------------------------------------------------------------- |
| Bash       | repo root     | `shellcheck -x bash/lib/*.sh`                                                    |
| Bash       | repo root     | `shellcheck -x --severity=warning bash/test/*.bats bash/test/*.bash`             |
| Bash       | repo root     | `shfmt -i 2 -d bash/lib bash/test` (`-w` rewrites)                               |
| Bash       | repo root     | `bats bash/test`, or one file: `bats bash/test/gh.bats`                          |
| TypeScript | `typescript/` | `npm test` (compiles, then runs `node --test`) and `npm run lint`                |
| Python     | `python/`     | `PYTHONPATH=src python3 -W error::ResourceWarning -m unittest discover -s tests` |

Bats may not be installed locally. CI uses the Ubuntu 24.04 package (1.10), so avoid features newer than
that.

## Adding or changing a helper

A helper is done when it has all three: its code, a test, and its row in the `README.md` tables.

- **Bash:** one module per concern in `bash/lib`, each function prefixed with the module's name
  (`download_file` in `download.sh`). Copy the include guard and `source` lines from a neighbouring module,
  and add a new module to `bash/lib/all.sh`.
- **TypeScript:** export it from `typescript/src/index.ts`. Tests sit beside the source as `*.test.ts`.
- **Python:** a module in `python/src/scripts_common`, with `python/tests/test_<module>.py`.

Before writing a helper, check whether the platform or a dependency already does the job. The TypeScript
package depends on `semver` and `which` for that reason, so versions and PATH lookups are not hand-written.

## Constraints

- Consumers copy the whole of `bash/lib` into their repos with `bash/lib/update.sh`, so everything in that
  folder ships. Keep tests and development files out of it.
- `bash/lib/update.sh` runs piped from curl before any module exists, so it sources nothing and needs only
  curl and tar, plus git to find the folder when no `--dest` is given.
- Bash tests fake system commands (sudo, apt-get, systemctl, curl) with `bash/test/stub.bash`. A test never
  installs anything, needs root or reaches the network.
- The Python package uses the standard library only.
- TypeScript dependencies are pinned to exact versions, and a runtime dependency has to support the Node
  range in `typescript/package.json` `engines`.
- Lines are at most 110 columns (`.editorconfig`). TypeScript and Markdown follow Prettier's style.

## Releases

semantic-release tags `vX.Y.Z` from `main` and publishes the TypeScript package, reading Conventional
Commits: `fix:` is a patch, `feat:` a minor, a `BREAKING CHANGE:` footer a major. Choose the type by what
the change does to consumers. Leave the placeholder version in `typescript/package.json` alone.
