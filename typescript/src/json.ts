/** @fileoverview Reads and writes JSON files. */

import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import path from "node:path";

/**
 * Reads a JSON file. Returns `unknown`: narrow it before use.
 *
 * @throws {Error} When the file cannot be read.
 * @throws {SyntaxError} When the file is not JSON.
 */
export function readJsonFile(filePath: string): unknown {
  return JSON.parse(readFileSync(filePath, "utf8"));
}

/**
 * Writes a value as JSON indented by two spaces with a trailing newline, the layout Prettier and npm keep.
 * Creates the file's folder when it is missing.
 *
 * @throws {Error} When the file cannot be written.
 */
export function writeJsonFile(filePath: string, value: unknown): void {
  mkdirSync(path.dirname(filePath), { recursive: true });
  writeFileSync(filePath, `${JSON.stringify(value, null, 2)}\n`, "utf8");
}
