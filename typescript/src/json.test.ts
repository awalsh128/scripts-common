import assert from "node:assert/strict";
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import { after, before, describe, it } from "node:test";

import { readJsonFile, writeJsonFile } from "./json.js";

describe("JSON files", () => {
  let folder = "";

  before(() => {
    folder = mkdtempSync(path.join(tmpdir(), "scripts-common-json-"));
  });

  after(() => {
    rmSync(folder, { recursive: true, force: true });
  });

  it("readJsonFile returns the parsed value", () => {
    const file = path.join(folder, "read.json");
    writeFileSync(file, '{"name": "pkg", "tags": [1, 2]}');

    const value = readJsonFile(file);

    assert.deepEqual(value, { name: "pkg", tags: [1, 2] });
  });

  it("readJsonFile throws a SyntaxError when the file is not JSON", () => {
    const file = path.join(folder, "broken.json");
    writeFileSync(file, "{not json");

    assert.throws(() => readJsonFile(file), SyntaxError);
  });

  it("writeJsonFile writes two-space JSON with a trailing newline", () => {
    const file = path.join(folder, "write.json");

    writeJsonFile(file, { name: "pkg" });

    assert.equal(readFileSync(file, "utf8"), '{\n  "name": "pkg"\n}\n');
  });

  it("writeJsonFile creates the folder when it is missing", () => {
    const file = path.join(folder, "new", "nested", "write.json");

    writeJsonFile(file, [1]);

    assert.deepEqual(readJsonFile(file), [1]);
  });
});
