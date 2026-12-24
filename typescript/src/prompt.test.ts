import assert from "node:assert/strict";
import { PassThrough } from "node:stream";
import { describe, it } from "node:test";

import { confirm } from "./prompt.js";

/** A stream holding one typed reply, which reports itself as a terminal unless told otherwise. */
function typed(reply: string, isTTY = true): PassThrough & { isTTY: boolean } {
  const input = Object.assign(new PassThrough(), { isTTY });
  input.end(reply);
  return input;
}

/** Collects what a prompt writes. */
function capture(): { output: PassThrough; text: () => string } {
  const output = new PassThrough();
  const chunks: string[] = [];
  output.on("data", (chunk: Buffer) => chunks.push(chunk.toString()));
  return { output, text: () => chunks.join("") };
}

describe("confirm", () => {
  it("returns true when the reply is y", async () => {
    const answer = await confirm("Delete?", { input: typed("y\n"), output: capture().output });

    assert.equal(answer, true);
  });

  it("returns true when the reply is Yes in any case", async () => {
    const answer = await confirm("Delete?", { input: typed("YES\n"), output: capture().output });

    assert.equal(answer, true);
  });

  it("returns false when the reply is n and the default is yes", async () => {
    const answer = await confirm("Continue?", {
      default: true,
      input: typed("n\n"),
      output: capture().output,
    });

    assert.equal(answer, false);
  });

  it("returns the default when the reply is empty", async () => {
    const answer = await confirm("Continue?", {
      default: true,
      input: typed("\n"),
      output: capture().output,
    });

    assert.equal(answer, true);
  });

  it("returns the default when the input ends without a reply", async () => {
    const answer = await confirm("Delete?", { input: typed(""), output: capture().output });

    assert.equal(answer, false);
  });

  it("returns the default without asking when the input is not a terminal", async () => {
    const written = capture();

    const answer = await confirm("Continue?", {
      default: true,
      input: typed("n\n", false),
      output: written.output,
    });

    assert.equal(answer, true);
    assert.equal(written.text(), "");
  });

  it("shows which answer is the default", async () => {
    const written = capture();

    await confirm("Delete?", { input: typed("n\n"), output: written.output });

    assert.match(written.text(), /^Delete\? \[y\/N\] /);
  });
});
