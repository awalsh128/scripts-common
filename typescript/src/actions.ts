/**
 * @fileoverview Reads the `uses:` references of GitHub Actions workflows and resolves them against the
 * action's repository, for scripts that check or update SHA pins.
 */

import semver from "semver";

import { isCommitSha, remoteRefCommit, remoteTags } from "./git.js";
import type { RunOptions } from "./proc.js";

/** A workflow's reference to an action in a GitHub repository, such as `actions/checkout@v4`. */
export interface ActionRef {
  /** The repository as `owner/name`, without any path to a sub-action. */
  repo: string;
  /** The branch, tag or commit SHA after the `@`. */
  ref: string;
}

/** Options for the functions that read an action's repository. */
export interface ActionRemoteOptions extends RunOptions {
  /** Repository to read in place of the action's own on github.com, such as a mirror. */
  remote?: string;
}

function remoteOf(action: ActionRef, options: ActionRemoteOptions): string {
  return options.remote ?? `https://github.com/${action.repo}.git`;
}

/**
 * Parses the value of a `uses:` key.
 *
 * @return The reference, or undefined for one that names no GitHub repository and ref: a local action
 *     (`./path`), a container image (`docker://...`) or a value with no `@`.
 */
export function parseActionRef(uses: string): ActionRef | undefined {
  if (uses.startsWith("./") || uses.startsWith("docker://")) {
    return undefined;
  }
  const [actionPath, ref, ...rest] = uses.split("@");
  const [owner, name] = (actionPath ?? "").split("/");
  if (!owner || !name || !ref || rest.length > 0) {
    return undefined;
  }
  return { repo: `${owner}/${name}`, ref };
}

/**
 * Returns the commit an action reference points to: the ref itself when it is already a full SHA, otherwise
 * what the branch or tag resolves to in the action's repository. Returns undefined when it resolves to
 * nothing or the repository cannot be reached.
 */
export function actionCommit(action: ActionRef, options: ActionRemoteOptions = {}): string | undefined {
  if (isCommitSha(action.ref)) {
    return action.ref.toLowerCase();
  }
  return remoteRefCommit(remoteOf(action, options), action.ref, options);
}

/**
 * Returns the highest version tag of the action's repository that points to a commit, such as `v4.2.2` for
 * the comment beside a SHA pin, or undefined when no version tag does. Moving tags such as `v4` are not
 * versions and are skipped.
 *
 * @throws {RunError} When the repository cannot be read.
 */
export function actionVersion(
  action: ActionRef,
  commit: string,
  options: ActionRemoteOptions = {},
): string | undefined {
  const versions: string[] = [];
  for (const [tag, tagCommit] of remoteTags(remoteOf(action, options), options)) {
    if (tagCommit === commit.toLowerCase() && semver.valid(tag) !== null) {
      versions.push(tag);
    }
  }
  return versions.sort(semver.compare).at(-1);
}
