#!/usr/bin/env python3
"""Fails when code is copied instead of reused.

1. The same block of MIN_LINES lines in two places of the QML, shell or Lua
   files: move it to a component, service or function and use it from both.
2. A hex colour in a QML file other than Theme.qml: use the theme's colours.

Blank lines, comments, imports and lone brackets do not count as lines.
An exception needs `lint-reuse: allow` in a comment on the line above.
"""

import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MIN_LINES = int(os.environ.get("MIN_LINES", "8"))
THEME = "Theme.qml"
SKIP = re.compile(r"^(//|#|--|import\b|pragma\b|[\[\](){},;]*$)")
COLOUR = re.compile(r"""["']#[0-9a-fA-F]{3,8}["']""")
ALLOW = "lint-reuse: allow"


def sources():
    for folder in ("home", "scripts", ".githooks"):
        for path in sorted((ROOT / folder).rglob("*")):
            if path.is_file() and (path.suffix in {".qml", ".lua", ".sh"} or folder == ".githooks"):
                yield path
    yield ROOT / "install.sh"


def code_lines(path):
    """(line number, text) of the lines that count."""
    found = []
    allowed = False
    for number, raw in enumerate(path.read_text().splitlines(), 1):
        text = " ".join(raw.split())
        if not SKIP.match(text) and not allowed:
            found.append((number, text))
        allowed = ALLOW in text
    return found


def main():
    problems = []
    seen = {}
    for path in sources():
        name = path.relative_to(ROOT)
        lines = code_lines(path)
        if path.suffix == ".qml" and path.name != THEME:
            problems += [f"{name}:{n}: hex colour, use Theme" for n, text in lines if COLOUR.search(text)]
        reported_to = -1
        for i in range(len(lines) - MIN_LINES + 1):
            block = tuple(text for _, text in lines[i : i + MIN_LINES])
            first = seen.setdefault(block, (name, i, lines[i][0]))
            overlaps = first[0] == name and i - first[1] < MIN_LINES
            if overlaps or i <= reported_to:
                continue
            reported_to = i + MIN_LINES - 1
            problems.append(f"{name}:{lines[i][0]}: same {MIN_LINES} lines as {first[0]}:{first[2]}, reuse them")
    print("\n".join(problems), end="\n" if problems else "")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
