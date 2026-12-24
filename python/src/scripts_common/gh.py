"""Calls the GitHub CLI (gh), which must be installed and signed in."""

import json
from typing import Any

from scripts_common.proc import run


def gh(*args: str, input: str | None = None) -> str:
    """Returns the stripped stdout of gh run with the given arguments.

    Args:
        input: Text written to gh's stdin.

    Raises:
        RunError: gh is missing or failed. The message holds gh's stderr.
    """
    return run(["gh", *args], input=input)


def gh_api(endpoint: str, *flags: str, body: Any = None, paginate: bool = False) -> Any:
    """Returns the parsed JSON response of `gh api <endpoint>`.

    Args:
        flags: Extra `gh api` flags, such as "--method", "PATCH".
        body: Sent as the JSON request body, which makes the request a POST unless a flag says otherwise.
        paginate: Fetches every page and returns a list with one entry per page.

    Raises:
        RunError: gh is missing or the request failed.
        json.JSONDecodeError: The response is not JSON, as with an empty 204 response.
    """
    command = ["api", *flags]
    if paginate:
        command += ["--paginate", "--slurp"]
    if body is not None:
        command += ["--input", "-"]
    response = gh(*command, endpoint, input=None if body is None else json.dumps(body))
    return json.loads(response)
