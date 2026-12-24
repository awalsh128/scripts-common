/** @fileoverview Reads from a git repository with the git CLI. */

import semver from "semver";

import { run, tryRun, type RunOptions } from "./proc.js";

/**
 * Runs git and returns its trimmed stdout.
 *
 * @throws {RunError} When git fails.
 */
export function git(args: readonly string[], options: RunOptions = {}): string {
  return run("git", args, options);
}

/** Runs git and returns its trimmed stdout, or undefined when git fails. */
export function tryGit(args: readonly string[], options: RunOptions = {}): string | undefined {
  const result = tryRun("git", args, options);
  return result.ok ? result.stdout.trim() : undefined;
}

/**
 * Returns the highest version tag reachable from a ref, compared as semver, or undefined when none matches.
 * Tags are `v` followed by a version (`v1.2.3`, `v2.0.0-rc.1`).
 *
 * @param pattern Further limits the tags, for example `/^v\d+\.\d+\.\d+$/` for official releases only.
 * @throws {RunError} When git fails, for example because the ref does not exist.
 */
export function latestTag(ref: string, pattern?: RegExp, options: RunOptions = {}): string | undefined {
  const tags = git(["tag", "--merged", ref, "--list", "v[0-9]*"], options)
    .split("\n")
    .filter((tag) => semver.valid(tag) !== null && (pattern?.test(tag) ?? true));
  return tags.sort(semver.compare).at(-1);
}

/** Returns whether a ref is a full commit SHA: 40 hex characters. */
export function isCommitSha(ref: string): boolean {
  return /^[0-9a-f]{40}$/i.test(ref);
}

/** One line of `git ls-remote`: the SHA and the ref it belongs to. */
interface RemoteRef {
  sha: string;
  ref: string;
  /** True for the `^{}` line that gives the commit an annotated tag points to. */
  peeled: boolean;
}

function parseRemoteRefs(lsRemoteOutput: string): RemoteRef[] {
  const refs: RemoteRef[] = [];
  for (const line of lsRemoteOutput.split("\n")) {
    const [sha, name] = line.split("\t");
    if (!sha || !name) {
      continue;
    }
    const peeled = name.endsWith("^{}");
    refs.push({ sha: sha.toLowerCase(), ref: peeled ? name.slice(0, -"^{}".length) : name, peeled });
  }
  return refs;
}

/**
 * Returns every tag of a remote with the commit it points to, read without cloning. An annotated tag maps to
 * its commit, not to the tag object.
 *
 * @param remote A URL or a path to a repository.
 * @throws {RunError} When git fails, for example because the remote cannot be reached.
 */
export function remoteTags(remote: string, options: RunOptions = {}): Map<string, string> {
  const tags = new Map<string, string>();
  for (const { sha, ref, peeled } of parseRemoteRefs(git(["ls-remote", "--tags", remote], options))) {
    const tag = ref.slice("refs/tags/".length);
    if (peeled || !tags.has(tag)) {
      tags.set(tag, sha);
    }
  }
  return tags;
}

/**
 * Returns the commit a branch or tag of a remote points to, read without cloning, or undefined when the
 * remote has no such ref or cannot be reached.
 *
 * @param remote A URL or a path to a repository.
 */
export function remoteRefCommit(remote: string, ref: string, options: RunOptions = {}): string | undefined {
  // Asking for "<ref>^{}" as well makes git list the commit behind an annotated tag.
  const output = tryGit(["ls-remote", remote, ref, `${ref}^{}`], options);
  if (output === undefined) {
    return undefined;
  }
  const refs = parseRemoteRefs(output);
  const commit = refs.find((candidate) => candidate.peeled) ?? refs[0];
  return commit?.sha;
}
