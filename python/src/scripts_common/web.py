"""Fetches URLs with urllib: a User-Agent, a timeout, an optional size cap, and one error type."""

import json
import urllib.error
import urllib.request
from typing import Any

DEFAULT_USER_AGENT = "scripts-common (+https://github.com/awalsh128/scripts-common)"


class FetchError(Exception):
    """A request failed: no connection, a timeout, an HTTP error status or a response over the size cap."""


def fetch(
    url: str,
    *,
    token: str | None = None,
    json_body: Any = None,
    headers: dict[str, str] | None = None,
    user_agent: str = DEFAULT_USER_AGENT,
    timeout: float = 30,
    max_bytes: int | None = None,
) -> bytes:
    """Returns the body of a GET, or a POST when json_body is given (sent as JSON).

    Args:
        token: Sent as "Authorization: Bearer <token>".
        headers: Extra headers. They win over the defaults.
        max_bytes: Largest body accepted.

    Raises:
        FetchError: The request failed. HTTP errors include the status and the start of the response body.
    """
    request_headers = {"User-Agent": user_agent}
    if token:
        request_headers["Authorization"] = f"Bearer {token}"
    data = None
    if json_body is not None:
        data = json.dumps(json_body).encode()
        request_headers["Content-Type"] = "application/json"
    request_headers.update(headers or {})
    request = urllib.request.Request(url, data=data, headers=request_headers)
    try:
        with urllib.request.urlopen(request, timeout=timeout) as response:
            body = response.read() if max_bytes is None else response.read(max_bytes + 1)
    except urllib.error.HTTPError as error:
        with error:
            detail = error.read().decode(errors="replace")[:300]
        raise FetchError(f"{url}: HTTP {error.code} {detail}") from error
    except OSError as error:
        raise FetchError(f"could not fetch {url}: {error}") from error
    if max_bytes is not None and len(body) > max_bytes:
        raise FetchError(f"{url} is larger than {max_bytes} bytes")
    return body
