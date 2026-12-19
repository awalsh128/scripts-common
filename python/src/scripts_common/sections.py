"""Rewrites a generated section of a text file between two marker lines, such as
<!-- posts:start --> and <!-- posts:end --> in Markdown, HTML or XML.
"""

import re
from pathlib import Path


def replace_between(content: str, start: str, end: str, body: str, *, padding: str = "\n\n") -> str:
    """Returns content with everything between the first start marker and the next end marker replaced by body.

    The markers stay. padding goes on both sides of body: a blank line by default, which Markdown needs to
    render the section, or "\\n" for tight XML.

    Raises:
        ValueError: The markers are missing or out of order.
    """
    pattern = re.compile(re.escape(start) + r".*?" + re.escape(end), re.DOTALL)
    if not pattern.search(content):
        raise ValueError(f"markers not found; expected {start!r} ... {end!r}")
    return pattern.sub(lambda _: f"{start}{padding}{body}{padding}{end}", content, count=1)


def write_if_changed(path: Path, content: str) -> bool:
    """Writes content to path, creating parent folders, unless the file already holds it.

    Returns:
        True when the file was written, so the caller can report it.
    """
    if path.exists() and path.read_text(encoding="utf-8") == content:
        return False
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")
    return True


def update_between(path: Path, start: str, end: str, body: str, *, padding: str = "\n\n") -> bool:
    """Rewrites the section of the file at path between the markers. See replace_between.

    Returns:
        True when the file changed.

    Raises:
        ValueError: The markers are missing or out of order.
    """
    content = path.read_text(encoding="utf-8")
    return write_if_changed(path, replace_between(content, start, end, body, padding=padding))
