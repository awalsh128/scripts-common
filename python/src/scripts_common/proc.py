"""Runs child processes without a shell and reports failures with the command line and its stderr."""

import subprocess
from collections.abc import Mapping, Sequence
from pathlib import Path


class RunError(Exception):
    """A command could not start or exited with a non-zero status.

    Attributes:
        returncode: The exit status, or None when the command could not start.
        stderr: What the command wrote to stderr.
    """

    def __init__(self, message: str, returncode: int | None = None, stderr: str = ""):
        super().__init__(message)
        self.returncode = returncode
        self.stderr = stderr


def run(
    command: Sequence[str],
    *,
    cwd: str | Path | None = None,
    input: str | None = None,
    env: Mapping[str, str] | None = None,
) -> str:
    """Returns the stdout of a command with surrounding whitespace stripped.

    Args:
        cwd: Working directory. Defaults to the current directory.
        input: Text written to the command's stdin. Without it, stdin is empty.
        env: Environment. Defaults to the current process's.

    Raises:
        RunError: The command could not start, for example because it is not installed, or exited with a
            non-zero status. The message holds the command line and its stderr.
    """
    command_line = " ".join(command)
    try:
        result = subprocess.run(
            command,
            cwd=cwd,
            env=env,
            # Without input the command gets an empty stdin, so it can never wait on the terminal.
            **({"stdin": subprocess.DEVNULL} if input is None else {"input": input}),
            capture_output=True,
            encoding="utf-8",
            check=False,
        )
    except OSError as error:
        raise RunError(f"Could not run '{command_line}': {error}") from error
    if result.returncode != 0:
        detail = result.stderr.strip() or f"exit status {result.returncode}"
        raise RunError(f"'{command_line}' failed: {detail}", result.returncode, result.stderr)
    return result.stdout.strip()
