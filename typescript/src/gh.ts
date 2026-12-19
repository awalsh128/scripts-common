/** @fileoverview Calls the GitHub CLI (gh), which must be installed and signed in. */

import { run, type RunOptions } from "./proc.js";

/**
 * Runs gh and returns its trimmed stdout.
 *
 * @throws {RunError} When gh is missing or fails. The message holds gh's stderr.
 */
export function gh(args: readonly string[], options: RunOptions = {}): string {
  return run("gh", args, options);
}

/**
 * Runs gh and parses its stdout as JSON. Returns `unknown`: narrow it before use.
 *
 * @throws {RunError} When gh is missing or fails.
 * @throws {SyntaxError} When the output is not JSON.
 */
export function ghJson(args: readonly string[], options: RunOptions = {}): unknown {
  return JSON.parse(gh(args, options));
}
