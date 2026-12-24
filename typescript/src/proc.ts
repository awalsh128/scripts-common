/**
 * @fileoverview Runs child processes synchronously, without a shell, and reports failures with the command
 * line and its stderr.
 */

import { spawnSync } from "node:child_process";

import which from "which";

/** Options for {@link run}, {@link tryRun} and {@link runInherit}. */
export interface RunOptions {
  /** Working directory. Defaults to the current directory. */
  cwd?: string;
  /** Text written to the command's stdin. */
  input?: string;
  /** Environment. Defaults to the current process's. */
  env?: NodeJS.ProcessEnv;
  /** Largest stdout or stderr, in bytes, before the command is stopped. Defaults to 64 MiB. */
  maxBuffer?: number;
}

/** What a command produced, as returned by {@link tryRun}. */
export interface RunResult {
  ok: boolean;
  /** Exit code, or null when a signal stopped the command. */
  status: number | null;
  stdout: string;
  stderr: string;
}

/** Thrown when a command cannot start or exits with a non-zero status. */
export class RunError extends Error {
  readonly result: RunResult | undefined;

  constructor(message: string, result?: RunResult) {
    super(message);
    this.name = "RunError";
    this.result = result;
  }
}

const DEFAULT_MAX_BUFFER = 64 * 1024 * 1024;

function commandLine(command: string, args: readonly string[]): string {
  return [command, ...args].join(" ");
}

/**
 * Runs a command and returns its exit status and output, whether or not it succeeded.
 *
 * @throws {RunError} When the command cannot be started, for example because it is not installed.
 */
export function tryRun(command: string, args: readonly string[] = [], options: RunOptions = {}): RunResult {
  const result = spawnSync(command, args, {
    cwd: options.cwd,
    env: options.env,
    input: options.input,
    encoding: "utf8",
    maxBuffer: options.maxBuffer ?? DEFAULT_MAX_BUFFER,
    stdio: "pipe",
  });
  if (result.error) {
    throw new RunError(`Could not run '${commandLine(command, args)}': ${result.error.message}`);
  }
  return { ok: result.status === 0, status: result.status, stdout: result.stdout, stderr: result.stderr };
}

/**
 * Runs a command and returns its stdout with surrounding whitespace trimmed.
 *
 * @throws {RunError} When the command cannot be started or exits with a non-zero status. The message holds
 *     the command line and its stderr.
 */
export function run(command: string, args: readonly string[] = [], options: RunOptions = {}): string {
  const result = tryRun(command, args, options);
  if (!result.ok) {
    const detail = result.stderr.trim() || `exit status ${String(result.status)}`;
    throw new RunError(`'${commandLine(command, args)}' failed: ${detail}`, result);
  }
  return result.stdout.trim();
}

/**
 * Runs a command with its output going straight to this process's stdout and stderr, for long or interactive
 * steps.
 *
 * @throws {RunError} When the command cannot be started or exits with a non-zero status.
 */
export function runInherit(command: string, args: readonly string[] = [], options: RunOptions = {}): void {
  const result = spawnSync(command, args, {
    cwd: options.cwd,
    env: options.env,
    stdio: "inherit",
  });
  if (result.error) {
    throw new RunError(`Could not run '${commandLine(command, args)}': ${result.error.message}`);
  }
  if (result.status !== 0) {
    throw new RunError(`'${commandLine(command, args)}' failed with exit status ${String(result.status)}`);
  }
}

/**
 * Returns whether a command can be run: a name found on PATH, or a path to an executable file. Follows the
 * platform's rules, such as PATHEXT on Windows.
 */
export function commandExists(command: string): boolean {
  return which.sync(command, { nothrow: true }) !== null;
}
