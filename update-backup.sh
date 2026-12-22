#!/bin/bash

extract_ids() {
    local parent_folder="$1"
    local output_file="$2"

    echo "" > "$output_file"

    find "$parent_folder" -type f -name "*.json" | while read -r json_file; do
        id_value=$(jq -r '.id' "$json_file")

        if [ ! -z "$id_value" ]; then
            echo "$id_value" >> "$output_file"
            echo -n "."
        fi
    done
    echo ""

    sort "$output_file" -o "$output_file"
}

echo "Processing backup..."

extract_ids "./node" "node_ids.txt"
extract_ids "./relation" "relation_ids.txt"
# files are named "<id>.<extension>" and are not JSON documents
find "./file" -type f ! -name ".gitignore" -exec basename {} \; | sed 's/\..*$//' | sort > "file_ids.txt"

# file ids are the ids of the elements they belong to, so they are excluded from the duplicate check
cat node_ids.txt relation_ids.txt | grep -v '^$' | sort > all_ids.txt

duplicates=$(uniq -d all_ids.txt)

if [[ -n "$duplicates" ]]; then
    echo "Error: Duplicate entries found within nodes and relations."
    echo "Duplicate IDs:"
    echo $duplicates
    exit 1
fi

echo "No duplicate ids found."

orphaned_files=$(comm -23 file_ids.txt all_ids.txt)

if [[ -n "$orphaned_files" ]]; then
    echo "Error: Files found without a corresponding node or relation."
    echo "Orphaned file IDs:"
    echo $orphaned_files
    exit 1
fi

echo "No orphaned files found."
echo ""

node_count=$(cat node_ids.txt | grep -v ^$ | wc -l)
relation_count=$(cat relation_ids.txt | grep -v ^$ | wc -l)
file_count=$(cat file_ids.txt | grep -v ^$ | wc -l)

echo "Nodes:     $node_count"
echo "Relations: $relation_count"
echo "Files:     $file_count"

# the types which exist in the dataset, sorted by code point, so that the result does not depend on the locale
node_types=$(find ./node -type f -name "*.json" -print0 | xargs -0 cat | jq -s '[.[].type] | unique')
relation_types=$(find ./relation -type f -name "*.json" -print0 | xargs -0 cat | jq -s '[.[].type] | unique')

echo "Node types:     $(echo "$node_types" | jq -r 'length')"
echo "Relation types: $(echo "$relation_types" | jq -r 'length')"

jq --argjson node_count "$node_count" \
   --argjson relation_count "$relation_count" \
   --argjson file_count "$file_count" \
   --argjson node_types "$node_types" \
   --argjson relation_types "$relation_types" \
   '. + {nodeCount: $node_count, relationCount: $relation_count, fileCount: $file_count, graphStructure: {nodeTypes: $node_types, relationTypes: $relation_types}}' \
   summary.json > summary.json.new || { echo "Error: summary.json could not be updated."; rm -f summary.json.new; exit 1; }
cat summary.json.new > summary.json
rm summary.json.new
