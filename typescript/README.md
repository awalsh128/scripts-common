# Scripts Common for TypeScript

Shared helpers for Node scripts: running child processes, `git` and `gh` calls, the latest semver tag on a
ref, GitHub Actions SHA pins, JSON files, a yes/no prompt and labelled status logging. An ES module for Node 22.13 or later, compiled to JavaScript with type
declarations.

```bash
npm install @awalsh128/scripts-common
```

```ts
import { git, latestTag, log } from "@awalsh128/scripts-common";

await log.runMain(() => {
  const tag = latestTag("origin/main", /^v\d+\.\d+\.\d+$/) ?? "none";
  log.info(`Latest release: ${tag}, HEAD: ${git(["rev-parse", "--short", "HEAD"])}`);
});
```

See the [full documentation](https://github.com/awalsh128/scripts-common#typescript) for every export, and the
Bash and Python helpers in the same repository.
