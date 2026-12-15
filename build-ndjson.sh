#!/usr/bin/env bash
#
# Builds the release layout of the dataset from the JSON sources: nodes and relations are grouped by their type and
# written as NDJSON, one element per line, sorted by id, into <output>/node/<Type>/000.ndjson and
# <output>/relation/<TYPE>/000.ndjson. A file holds at most 500 elements or 512 MiB, whichever is reached first.
# schema/, file/ and summary.json are copied as they are.
#
# Needs only bash, jq, sort, sed and awk. awk never parses JSON: jq prints "<type> TAB <id> TAB <compact json>" (compact
# JSON never contains a raw tab or line break) and awk only splits those lines into files.
#
# Usage: ./build-ndjson.sh <output folder>
set -euo pipefail

output="${1:?Usage: $0 <output folder>}"
max_lines="${MAX_LINES_PER_FILE:-500}"
max_bytes="${MAX_BYTES_PER_FILE:-536870912}"
export LC_ALL=C

if [[ -e "$output" ]] && [[ -n "$(ls -A "$output")" ]]; then
    echo "Output folder $output must not exist or be empty." >&2
    exit 1
fi
mkdir -p "$output"

cp summary.json "$output/summary.json"
cp -r schema file "$output/"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

build_kind() {
    local kind="$1"
    # one jq process for all files, spawning one per file would take minutes; xargs only splits the argument list
    find "$kind" -type f -name '*.json' -print0 \
        | xargs -0 jq -r '
            if (.type | type) == "string" and (.type | test("^[A-Za-z][A-Za-z0-9_]*$")) and (.id | type) == "string"
            then .type + "\t" + .id + "\t" + tojson
            else error("element without usable type or id: " + tojson)
            end' \
        | sort -s -t $'\t' -k1,1 -k2,2 > "$tmp/$kind.tsv"

    # first pass counts the lines per type, so that the file names get as many digits as needed
    cut -f1 "$tmp/$kind.tsv" | uniq -c | awk '{print $2 "\t" $1}' > "$tmp/$kind.counts"

    awk -F'\t' -v kind="$kind" -v out="$output" -v max_lines="$max_lines" -v max_bytes="$max_bytes" '
        NR == FNR { files = int(($2 + max_lines - 1) / max_lines); digits[$1] = length(files - 1) < 3 ? 3 : length(files - 1); next }
        {
            type = $1
            line = $3
            size = length(line) + 1
            if (type != current || lines >= max_lines || (lines > 0 && bytes + size > max_bytes)) {
                if (current != "" && file != "") close(file)
                if (type != current) { number = 0; current = type } else { number++ }
                name = number ""
                while (length(name) < digits[type]) name = "0" name
                dir = out "/" kind "/" type
                system("mkdir -p \"" dir "\"")
                file = dir "/" name ".ndjson"
                lines = 0; bytes = 0
            }
            print line > file
            lines++; bytes += size
        }' "$tmp/$kind.counts" "$tmp/$kind.tsv"
}

build_kind node
build_kind relation

# the number of elements and their ids must not change
for kind in node relation; do
    expected="$(find "$kind" -type f -name '*.json' -print0 | xargs -0 jq -r .id | sort)"
    actual="$(find "$output/$kind" -type f -name '*.ndjson' -print0 | xargs -0 cat | jq -r .id | sort)"
    if [[ "$expected" != "$actual" ]]; then
        echo "The $kind ids of the sources and of the built NDJSON files differ." >&2
        exit 1
    fi
    echo "$kind: $(printf '%s\n' "$actual" | wc -l) elements"
done
