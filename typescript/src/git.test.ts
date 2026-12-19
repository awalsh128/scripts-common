import assert from "node:assert/strict";
import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import { after, before, describe, it } from "node:test";

import { git, latestTag, tryGit } from "./git.js";

const OFFICIAL = /^v\d+\.\d+\.\d+$/;

describe("git helpers", () => {
  let repo = "";

  before(() => {
    repo = mkdtempSync(path.join(tmpdir(), "scripts-common-git-"));
    git(["init", "-q", "-b", "main"], { cwd: repo });
    const commit = ["-c", "user.name=t", "-c", "user.email=t@example.com", "commit", "-q", "--allow-empty"];
    git([...commit, "-m", "one"], { cwd: repo });
    // v1.10.0 sorts after v1.9.0 only when compared as versions, not as text.
    for (const tag of ["v1.9.0", "v1.10.0", "v2.0.0-rc.1", "not-a-version"]) {
      git(["tag", tag], { cwd: repo });
    }
  });

  after(() => {
    rmSync(repo, { recursive: true, force: true });
  });

  it("latestTag returns the highest version, release candidates included", () => {
    assert.equal(latestTag("HEAD", undefined, { cwd: repo }), "v2.0.0-rc.1");
  });

  it("latestTag with a pattern returns the highest matching version", () => {
    assert.equal(latestTag("HEAD", OFFICIAL, { cwd: repo }), "v1.10.0");
  });

  it("latestTag returns undefined when no tag matches", () => {
    assert.equal(latestTag("HEAD", /^v9\./, { cwd: repo }), undefined);
  });

  it("tryGit returns undefined when git fails", () => {
    assert.equal(tryGit(["rev-parse", "no-such-ref"], { cwd: repo }), undefined);
  });
});
