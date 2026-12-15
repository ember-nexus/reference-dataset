#!/usr/bin/env python3
"""Checks the formatting of the dataset.

- node/ and relation/: NDJSON, i.e. one compact JSON object per line, without blank lines and with a final newline.
  The type of every element has to be the name of its folder.
- schema/*.json and summary.json: JSON, indented by two spaces.

Checks the release layout built by build-ndjson.sh, it is not meant for the JSON sources.

Usage: ./lint-ndjson.py [folder of the built dataset, default: current folder]
"""

import json
import re
import sys
from pathlib import Path

STRING = re.compile(r'"(?:\\.|[^"\\])*"')
WHITESPACE = re.compile(r'\s')


def reject_constant(value):
    raise ValueError(f'{value} is not valid JSON')


def parse(text):
    return json.loads(text, parse_constant=reject_constant)


def check_ndjson(path):
    text = path.read_bytes().decode('utf-8')
    if not text.endswith('\n'):
        yield f'{path}: has to end with a newline'
    for number, line in enumerate(text.removesuffix('\n').split('\n'), 1):
        try:
            element = parse(line)
        except ValueError as error:
            yield f'{path}:{number}: invalid JSON: {error}'
            continue
        if not isinstance(element, dict):
            yield f'{path}:{number}: not a JSON object'
        elif element.get('type') != path.parent.name:
            yield f'{path}:{number}: element of type {element.get("type")} in the folder of {path.parent.name}'
        if WHITESPACE.search(STRING.sub('', line)):
            yield f'{path}:{number}: not compact, contains whitespace between tokens'


def check_json(path):
    text = path.read_bytes().decode('utf-8')
    try:
        data = parse(text)
    except ValueError as error:
        yield f'{path}: invalid JSON: {error}'
        return
    if text.rstrip('\n') != json.dumps(data, indent=2, ensure_ascii=False):
        yield f'{path}: not formatted with an indentation of two spaces'


def main():
    root = Path(sys.argv[1] if len(sys.argv) > 1 else '.').resolve()
    errors = []
    for folder in ('node', 'relation'):
        for path in sorted((root / folder).rglob('*')):
            if path.is_dir() or path.name == '.gitignore':
                continue
            if path.suffix != '.ndjson':
                errors.append(f'{path}: only .ndjson files are allowed in this folder')
                continue
            errors.extend(check_ndjson(path))
    for path in [*sorted((root / 'schema').glob('*.json')), root / 'summary.json']:
        errors.extend(check_json(path))

    for error in errors:
        print(error.replace(f'{root}/', ''))
    if errors:
        return 1
    print('All NDJSON and JSON files are valid and correctly formatted.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
