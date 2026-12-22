#!/bin/bash

# Lints and format-checks all JSON files; see lint-json.py for the rules. Needs only python3, no Docker.
#
# Usage: ./lint-json.sh

set -euo pipefail

exec python3 "$(dirname "$0")/lint-json.py" "$@"
