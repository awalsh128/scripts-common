import assert from "node:assert/strict";
import { describe, it } from "node:test";

import { commandExists, run, RunError, runInherit, tryRun } from "./proc.js";

const NODE = process.execPath;

describe("run", () => {
  it("returns trimmed stdout when the command succeeds", () => {
    const output = run(NODE, ["-e", "console.log('  hello  ')"]);

    assert.equal(output, "hello");
  });

  it("passes input to the command's stdin", () => {
    const output = run(NODE, ["-e", "process.stdin.pipe(process.stdout)"], { input: "piped" });

    assert.equal(output, "piped");
  });

  it("throws a RunError with the command line and stderr when the command fails", () => {
    const failing = () => run(NODE, ["-e", "console.error('bad thing'); process.exit(2)"]);

    assert.throws(failing, (error: unknown) => {
      assert.ok(error instanceof RunError);
      assert.match(error.message, /failed: bad thing$/);
      assert.equal(error.result?.status, 2);
      return true;
    });
  });

  it("throws a RunError when the command does not exist", () => {
    assert.throws(() => run("no-such-command-xyz"), RunError);
  });
});

describe("tryRun", () => {
  it("returns the status and output of a failing command without throwing", () => {
    const result = tryRun(NODE, ["-e", "process.stdout.write('out'); process.exit(3)"]);

    assert.deepEqual(result, { ok: false, status: 3, stdout: "out", stderr: "" });
  });
});

describe("runInherit", () => {
  it("throws a RunError when the command exits non-zero", () => {
    assert.throws(() => {
      runInherit(NODE, ["-e", "process.exit(1)"]);
    }, RunError);
  });
});

describe("commandExists", () => {
  it("returns true for a command on PATH", () => {
    assert.equal(commandExists("node"), true);
  });

  it("returns true for a path to an executable file", () => {
    assert.equal(commandExists(NODE), true);
  });

  it("returns false for a command that is not installed", () => {
    assert.equal(commandExists("no-such-command-xyz"), false);
  });
});
