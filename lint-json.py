#!/usr/bin/env python3
"""Lints and format-checks all JSON files below the given directory (default: current directory).

A file passes if it is valid JSON and is byte-identical to its own re-formatting with two spaces of indentation, unsorted
keys, unescaped unicode, a trailing newline, and number literals exactly as written (e.g. -0.00009920037 is not
rewritten as -9.920037e-05). All files are checked in one process, which takes about a second for thousands of files.

Usage: ./lint-json.py [directory]
"""

import json
import sys
from pathlib import Path

INDENT = "  "


class Number(str):
    """A number which keeps its literal, so that formatting does not change it."""


def fmt(value, level=0):
    if isinstance(value, dict):
        if not value:
            return "{}"
        pad = INDENT * (level + 1)
        items = [f"{pad}{json.dumps(k, ensure_ascii=False)}: {fmt(v, level + 1)}" for k, v in value.items()]
        return "{\n" + ",\n".join(items) + "\n" + INDENT * level + "}"
    if isinstance(value, list):
        if not value:
            return "[]"
        pad = INDENT * (level + 1)
        items = [pad + fmt(v, level + 1) for v in value]
        return "[\n" + ",\n".join(items) + "\n" + INDENT * level + "]"
    if isinstance(value, Number):
        return str(value)
    return json.dumps(value, ensure_ascii=False)


def main():
    root = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
    failures = 0
    count = 0
    for path in sorted(root.rglob("*.json")):
        if ".git" in path.parts:
            continue
        count += 1
        raw = path.read_text(encoding="utf-8")
        try:
            data = json.loads(raw, parse_float=Number, parse_int=Number)
        except ValueError as e:
            print(f"Invalid JSON: {path}: {e}")
            failures += 1
            continue
        if fmt(data) + "\n" != raw:
            print(f"Wrong formatting: {path}")
            failures += 1
    if failures:
        print(f"{failures} of {count} JSON files failed.")
        sys.exit(1)
    print(f"All {count} JSON files are valid and correctly formatted.")


if __name__ == "__main__":
    main()
