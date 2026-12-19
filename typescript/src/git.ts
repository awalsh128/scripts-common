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
