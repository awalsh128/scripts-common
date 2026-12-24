/**
 * @fileoverview Asks the person running a script to confirm. When the input is not a terminal, nobody can
 * answer, so the prompt takes its default instead of waiting.
 */

import { createInterface } from "node:readline";

/** Options for {@link confirm}. */
export interface ConfirmOptions {
  /** The answer for an empty reply, and when the input is not a terminal. Defaults to false. */
  default?: boolean;
  /** Where the reply is read from. Defaults to stdin. */
  input?: NodeJS.ReadableStream & { isTTY?: boolean };
  /** Where the question is written. Defaults to stdout. */
  output?: NodeJS.WritableStream;
}

/**
 * Asks a yes/no question and returns whether the reply starts with `y` or `Y`. An empty reply, input that
 * ends without one, and input that is not a terminal all give the default.
 */
export async function confirm(question: string, options: ConfirmOptions = {}): Promise<boolean> {
  const fallback = options.default ?? false;
  const input = options.input ?? process.stdin;
  if (input.isTTY !== true) {
    return fallback;
  }
  const hint = fallback ? "[Y/n]" : "[y/N]";
  const readline = createInterface({ input, output: options.output ?? process.stdout });
  try {
    // A reply arrives as a line. Input that ends without one only closes, which counts as an empty reply.
    const reply = await new Promise<string>((resolve) => {
      readline.once("line", resolve);
      readline.once("close", () => {
        resolve("");
      });
      readline.setPrompt(`${question} ${hint} `);
      readline.prompt();
    });
    const answer = reply.trim();
    if (answer === "") {
      return fallback;
    }
    return /^y/i.test(answer);
  } finally {
    readline.close();
  }
}
