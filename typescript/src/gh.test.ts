import assert from "node:assert/strict";
import { chmodSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import { after, before, describe, it } from "node:test";

import { ghJson } from "./gh.js";

// A stub gh on PATH stands in for the GitHub API: it echoes its arguments back as JSON.
describe("ghJson", () => {
  let binDir = "";
  let env: NodeJS.ProcessEnv = {};

  before(() => {
    binDir = mkdtempSync(path.join(tmpdir(), "scripts-common-gh-"));
    const stub = path.join(binDir, "gh");
    writeFileSync(stub, '#!/bin/sh\nprintf \'{"args":"%s"}\' "$*"\n');
    chmodSync(stub, 0o755);
    env = { ...process.env, PATH: `${binDir}${path.delimiter}${process.env["PATH"] ?? ""}` };
  });

  after(() => {
    rmSync(binDir, { recursive: true, force: true });
  });

  it("returns gh's output parsed as JSON", () => {
    const parsed = ghJson(["api", "repos/o/r"], { env });

    assert.deepEqual(parsed, { args: "api repos/o/r" });
  });
});
