/** @fileoverview Shared helpers for TypeScript and JavaScript scripts. */

export { commandExists, run, runInherit, tryRun, RunError, type RunOptions, type RunResult } from "./proc.js";
export { git, isCommitSha, latestTag, remoteRefCommit, remoteTags, tryGit } from "./git.js";
export { gh, ghJson } from "./gh.js";
export {
  actionCommit,
  actionVersion,
  parseActionRef,
  type ActionRef,
  type ActionRemoteOptions,
} from "./actions.js";
export { readJsonFile, writeJsonFile } from "./json.js";
export { confirm, type ConfirmOptions } from "./prompt.js";
export * as log from "./log.js";
