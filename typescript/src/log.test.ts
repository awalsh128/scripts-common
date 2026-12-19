import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { fileURLToPath } from "node:url";

import { tryRun } from "./proc.js";

const LOG_MODULE = fileURLToPath(new URL("./log.js", import.meta.url));

// Runs a snippet in a child process with the log module loaded, so its output and exit code can be read.
function runWithLog(body: string): ReturnType<typeof tryRun> {
  const script = `const log = await import(${JSON.stringify(LOG_MODULE)});\n${body}`;
  return tryRun(process.execPath, ["--input-type=module", "-e", script]);
}

describe("log", () => {
  it("info prints a labelled line to stdout without colour when it is not a terminal", () => {
    const result = runWithLog("log.info('working');");

    assert.equal(result.stdout, "INFO  working\n");
  });

  it("runMain prints the error message and exits 1 when main throws", () => {
    const result = runWithLog("await log.runMain(() => { throw new Error('broken'); });");

    assert.equal(result.status, 1);
    assert.equal(result.stderr, "ERROR broken\n");
  });

  it("runMain exits 0 when main succeeds", () => {
    const result = runWithLog("await log.runMain(async () => {});");

    assert.equal(result.status, 0);
  });
});
