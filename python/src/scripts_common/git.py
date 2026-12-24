"""Reads from a git repository with the git CLI."""

from pathlib import Path

from scripts_common.proc import run


def git(*args: str, cwd: str | Path | None = None) -> str:
    """Returns the stripped stdout of git run with the given arguments.

    Args:
        cwd: The repository, or a folder inside it. Defaults to the current directory.

    Raises:
        RunError: git is missing or failed.
    """
    return run(["git", *args], cwd=cwd)
