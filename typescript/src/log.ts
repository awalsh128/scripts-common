/**
 * @fileoverview Prefixed status lines for scripts, and a wrapper for a script's main function. Colour follows
 * NO_COLOR and is used only when the stream is a terminal.
 */

import { styleText } from "node:util";

type Colour = Parameters<typeof styleText>[0];

function write(stream: NodeJS.WriteStream, colour: Colour, label: string, message: string): void {
  stream.write(`${styleText(colour, label, { stream })} ${message}\n`);
}

/** Prints a progress line to stdout. */
export function info(message: string): void {
  write(process.stdout, "cyan", "INFO ", message);
}

/** Prints a finished step to stdout. */
export function ok(message: string): void {
  write(process.stdout, "green", "OK   ", message);
}

/** Prints a warning to stderr. */
export function warn(message: string): void {
  write(process.stderr, "yellow", "WARN ", message);
}

/** Prints an error to stderr. */
export function error(message: string): void {
  write(process.stderr, "red", "ERROR", message);
}

/**
 * Runs a script's main function. When it throws or rejects, prints the error's message (not its stack) and
 * sets the exit code to 1, so pending output still flushes.
 */
export async function runMain(main: () => unknown): Promise<void> {
  try {
    await main();
  } catch (caught) {
    error(caught instanceof Error ? caught.message : String(caught));
    process.exitCode = 1;
  }
}
