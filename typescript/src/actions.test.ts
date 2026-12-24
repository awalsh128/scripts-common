import assert from "node:assert/strict";
import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import { after, before, describe, it } from "node:test";

import { actionCommit, actionVersion, parseActionRef } from "./actions.js";
import { git } from "./git.js";

const FULL_SHA = "0123456789ABCDEF0123456789abcdef01234567";

describe("parseActionRef", () => {
  it("returns the repository and ref of an action", () => {
    assert.deepEqual(parseActionRef("actions/checkout@v4"), { repo: "actions/checkout", ref: "v4" });
  });

  it("drops the path to a sub-action", () => {
    const action = parseActionRef(`github/codeql-action/init@${FULL_SHA}`);

    assert.deepEqual(action, { repo: "github/codeql-action", ref: FULL_SHA });
  });

  for (const uses of ["./.github/actions/setup", "docker://alpine:3.20", "actions/checkout", "checkout@v4"]) {
    it(`returns undefined for ${uses}, which names no repository and ref`, () => {
      assert.equal(parseActionRef(uses), undefined);
    });
  }
});

describe("action repository lookups", () => {
  // A local repository stands in for the action's repository on github.com.
  let remote = "";
  let taggedCommit = "";
  let latestCommit = "";
  const action = { repo: "owner/action", ref: "v1" };

  before(() => {
    remote = mkdtempSync(path.join(tmpdir(), "scripts-common-actions-"));
    const commit = ["-c", "user.name=t", "-c", "user.email=t@example.com", "commit", "-q", "--allow-empty"];
    git(["init", "-q", "-b", "main"], { cwd: remote });
    git([...commit, "-m", "one"], { cwd: remote });
    taggedCommit = git(["rev-parse", "HEAD"], { cwd: remote });
    for (const tag of ["v1", "v1.2.0", "v1.10.0", "stable"]) {
      git(["tag", tag], { cwd: remote });
    }
    git([...commit, "-m", "two"], { cwd: remote });
    latestCommit = git(["rev-parse", "HEAD"], { cwd: remote });
  });

  after(() => {
    rmSync(remote, { recursive: true, force: true });
  });

  it("actionCommit returns a full SHA ref in lower case without reading the repository", () => {
    const pinned = { repo: "owner/action", ref: FULL_SHA };

    assert.equal(actionCommit(pinned, { remote: path.join(remote, "unreachable") }), FULL_SHA.toLowerCase());
  });

  it("actionCommit resolves a tag to its commit", () => {
    assert.equal(actionCommit(action, { remote }), taggedCommit);
  });

  it("actionCommit returns undefined for a ref the repository does not have", () => {
    assert.equal(actionCommit({ repo: "owner/action", ref: "v9" }, { remote }), undefined);
  });

  it("actionVersion returns the highest version tag on the commit, compared as versions", () => {
    assert.equal(actionVersion(action, taggedCommit, { remote }), "v1.10.0");
  });

  it("actionVersion returns undefined for a commit with no version tag", () => {
    assert.equal(actionVersion(action, latestCommit, { remote }), undefined);
  });
});
