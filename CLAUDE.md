# Working on the reference dataset

The dataset is a set of scenarios for the Ember Nexus API's tests. Elements are plain JSON files, one per node or
relation; there is no tooling on the host except `jq`, `bash` and `python3`.

## Layout

- `node/<scenario path>/<name>.json` and `relation/<scenario path>/<name>.json`: one element per file, formatted with two
  spaces (`./lint-json.sh` checks it). Nodes have `type`, `id`, `data`; relations also `start` and `end`. The `scenario`
  property in `data` repeats the folder path with dots, e.g. `endpoint.webdav.get`.
- `schema/`: schema definitions, `file/`: files of elements, named `<element id>.<extension>`, `summary.json`:
  versions (`version`, `backupVersion`) and counts, which the release workflow sets (`./update-backup.sh`), do not edit.
- The release does not contain this layout: `build-ndjson.sh` groups nodes and relations by type into NDJSON files for
  the fast loader of the API. Never edit or commit generated NDJSON.

## Adding or changing a scenario

1. Create a folder below `node/` and `relation/` named after the scenario, e.g. `endpoint/foo/bar`. Reuse the naming of
   neighbouring scenarios, and add a user with a token per scenario instead of sharing the ones of other scenarios, so
   that scenarios stay independent.
2. IDs are UUIDs of the new style, unique over nodes and relations. `./update-backup.sh` regenerates `node_ids.txt`,
   `relation_ids.txt`, `file_ids.txt` and fails on duplicate ids (it needs `moreutils`).
3. Run `./lint-json.sh` (formatting) and check that the build works:
   `./build-ndjson.sh /tmp/out && ./lint-ndjson.py /tmp/out`. The build fails if an element has no usable `type` or `id`
   and verifies that no element got lost or changed.
4. Add a line to the Unreleased section of `CHANGELOG.md`. Anything that existing tests of the API may notice
   (new scenarios which change counts, new types) is a reason for a minor release.

## Reviewing

Because every element is a file, a pull request shows exactly which elements of which scenario changed. Do not review the
generated archive, review the sources and let CI build and lint the archive.
