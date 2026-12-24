import assert from "node:assert/strict";
import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";
import { after, before, describe, it } from "node:test";

import { git, isCommitSha, latestTag, remoteRefCommit, remoteTags, tryGit } from "./git.js";

const OFFICIAL = /^v\d+\.\d+\.\d+$/;
const ANNOTATED_TAG = "annotated";

describe("git helpers", () => {
  let repo = "";
  let headCommit = "";

  before(() => {
    repo = mkdtempSync(path.join(tmpdir(), "scripts-common-git-"));
    git(["init", "-q", "-b", "main"], { cwd: repo });
    const commit = ["-c", "user.name=t", "-c", "user.email=t@example.com", "commit", "-q", "--allow-empty"];
    git([...commit, "-m", "one"], { cwd: repo });
    // v1.10.0 sorts after v1.9.0 only when compared as versions, not as text.
    for (const tag of ["v1.9.0", "v1.10.0", "v2.0.0-rc.1", "not-a-version"]) {
      git(["tag", tag], { cwd: repo });
    }
    headCommit = git(["rev-parse", "HEAD"], { cwd: repo });
    const annotate = [
      "-c",
      "user.name=t",
      "-c",
      "user.email=t@example.com",
      "tag",
      "--annotate",
      "-m",
      "note",
    ];
    git([...annotate, ANNOTATED_TAG], { cwd: repo });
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

  it("remoteTags maps each tag to its commit, annotated tags included", () => {
    const tags = remoteTags(repo);

    assert.equal(tags.get("v1.9.0"), headCommit);
    assert.equal(tags.get(ANNOTATED_TAG), headCommit);
    assert.equal(tags.size, 5);
  });

  it("remoteRefCommit returns the commit of a branch", () => {
    assert.equal(remoteRefCommit(repo, "main"), headCommit);
  });

  it("remoteRefCommit returns the commit an annotated tag points to, not the tag object", () => {
    assert.equal(remoteRefCommit(repo, ANNOTATED_TAG), headCommit);
  });

  it("remoteRefCommit returns undefined when the remote has no such ref", () => {
    assert.equal(remoteRefCommit(repo, "no-such-ref"), undefined);
  });

  it("remoteRefCommit returns undefined when the remote cannot be reached", () => {
    assert.equal(remoteRefCommit(path.join(repo, "no-such-repo"), "main"), undefined);
  });
});

describe("isCommitSha", () => {
  const FULL_SHA = "0123456789abcdef0123456789ABCDEF01234567";

  it("returns true for 40 hex characters of either case", () => {
    assert.equal(isCommitSha(FULL_SHA), true);
  });

  it("returns false for one character fewer", () => {
    assert.equal(isCommitSha(FULL_SHA.slice(1)), false);
  });

  it("returns false for one character more", () => {
    assert.equal(isCommitSha(`${FULL_SHA}0`), false);
  });

  it("returns false for a tag", () => {
    assert.equal(isCommitSha("v4"), false);
  });
});
