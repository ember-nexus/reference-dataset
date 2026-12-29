# Changelog
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## Unreleased

## 0.3.10 - 2026-12-29
### Added
- Endpoint scenario `endpoint.externalId`: external collections for customers, orders and a relation type, records with
  an external id, and an owner, a writer which may create records, a reader and an outsider, each with a token, to test
  external identifiers.

## 0.3.9 - 2026-12-28
### Added
- Endpoint scenario `endpoint.rendition`: an admin with tokens for the capabilities `rendition.write`,
  `rendition.write.thumbnail` and an unrelated one, plus an outsider with a token, to test the rendition endpoints.

## 0.3.8 - 2026-12-22
### Added
- Endpoint scenario `endpoint.worker`: an admin whose token has the capability `worker.define` (and one without it),
  two users which workers run as (`runner`, `runnerTwo`), a writer which creates the elements workers react to and an
  outsider without any role, each with a token, to test the worker and job endpoints.

### Changed
- The release runs `update-backup.sh`, so `nodeCount`, `relationCount`, `fileCount` and `graphStructure` of `summary.json` match the released
  scenarios (they were outdated), and a release fails on duplicate ids or files without an element.
- JSON lint runs as one Python script (`lint-json.py`) instead of one `jsonlint` process per file: about 1 second instead
  of several minutes, and without Docker. Rules are unchanged (valid JSON, two spaces, number literals kept as written).

## 0.3.7 - 2026-12-16
### Added
- Endpoint scenario `endpoint.webdav.copy`: a folder tree with files, implicit and invisible elements, an owner and a user
  who may only read it, to test WebDAV `COPY`.

## 0.3.6 - 2026-12-16
### Added
- Endpoint scenario `endpoint.webdav.move`: an empty folder with an owner and a user who may only read it, to test WebDAV
  `MOVE`.

## 0.3.5 - 2026-12-16
### Added
- Endpoint scenario `endpoint.webdav.lock`: an empty folder with an owner, a second user who may write to it, an admin and a user
  who may only read it, to test WebDAV `LOCK` and `UNLOCK`.

## 0.3.4 - 2026-12-15
### Added
- Endpoint scenario `endpoint.webdav.mkcol`: an empty folder with an owner and a user who may only read it, to test WebDAV
  `MKCOL`.

## 0.3.3 - 2026-12-15
### Added
- Endpoint scenario `endpoint.webdav.propfind`: a tree of files and folders with implicit elements, an element which is
  not part of the tree, and a user who may only read some of the elements, to test WebDAV `PROPFIND`.

## 0.3.2 - 2026-12-15

## 0.3.1 - 2026-12-15
### Changed
- Releases write their version into the `version` property of `summary.json` as well (it was `dev`), so that the API
  recognises the dataset as a backup of the current format instead of a legacy one.

## 0.3.0 - 2026-12-15
### Changed
- The release now contains the dataset as `reference-dataset.zip` (a release asset), in which nodes and relations are
  [NDJSON](https://github.com/ndjson/ndjson-spec) grouped by type: `node/<type>/000.ndjson` and
  `relation/<type>/000.ndjson`, one element per line, at most 500 elements or 512 MiB per file. Loading the dataset is
  much faster, but it requires an API version which reads NDJSON backups; older versions load no nodes and relations
  from it. The repository itself still stores one JSON file per element, grouped by scenario; the archive is built from
  it by `build-ndjson.sh`. The source archive of the tag is not usable by the API anymore, download the asset instead.

## 0.2.3 - 2026-12-14
### Added
- Endpoint scenarios `endpoint.webdav.get`, `endpoint.webdav.head`, `endpoint.webdav.put` and `endpoint.webdav.delete`:
  trees of elements of the types `File` and `Folder` together with implicit files and folders (elements which have a
  file or own one without being of those types), each with a user and a token, to test the WebDAV endpoints. The put
  scenario also has a user who may only read the tree, the delete scenario a file which is owned by two folders.
- A tree of files and folders for the anonymous user in the scenario `general.anonymousUser`, folder `webdav`, to test
  WebDAV clients which can't send a token.

## 0.2.2 - 2026-12-05
### Added
- Endpoint scenario `endpoint.search.geo`: the types `Venue` (a `point` property `location`) and `DeliveryZone` (a
  `polygon` property `area`, one zone with a hole) with schemas and geo indices, places in and around Berlin, one venue
  and one zone owned by another user, and a user with a token, to test geospatial searches (points near a position,
  areas which contain a point) and the geo functions of Expr in search expressions.

## 0.2.1 - 2026-12-05
### Added
- Endpoint scenario `endpoint.search.embedding`: the type `KnowledgeArticle` with a schema whose vector property
  `descriptionEmbedding` is calculated by the embedding provider `test` from the title and the description, articles with
  precomputed vectors (model `sentence-transformers/all-MiniLM-L6-v2`), one of them owned by another user, and a user
  with the role `search` and tokens with and without the capability `embedding.create`, to test the search step
  `text-embedding` and kNN searches.

## 0.2.0 - 2026-12-04
### Changed
- The properties `created` and `updated` of all elements are renamed to `createdAt` and `updatedAt`, as the API renamed
  them. Older API versions can not load this dataset, newer ones also load the older releases.

## 0.1.8 - 2026-12-02

## 0.1.7 - 2026-11-30

## 0.1.6 - 2026-11-30
### Added
- Endpoint scenario `endpoint.user.roles`: users with and without role assignments (the internal property `_roles`),
  assignments of different issuers and of a role which is not defined, and tokens with and without `capabilities`, to
  test the role and capability endpoints, `GET /me` and `POST /token` with capabilities. Some users are meant for
  the roles `role-manager` and `indexer`, which are only defined by a custom instance configuration.

## 0.1.5 - 2026-11-29
### Added
- Endpoint scenario `endpoint.search.postSavedSearch`: saved searches (`SavedSearch` nodes with a stored pipeline in
  `query`) with users who may only run, only read or neither run nor read them, an inherited `HAS_EXECUTE_ACCESS`
  through a group, and a saved search whose stored query is not valid anymore.

### Changed
- Security scenario `security.grantMatrix`: givers who hold "every access" now also hold `HAS_EXECUTE_ACCESS`, as
  `OWNS` and `IS_IN_GROUP` hand out all seven accesses. The scenarios `allSix*` are renamed to `allSeven*`, and the
  new scenario `isingroup-user-allButExecute` has a giver who holds every access but `HAS_EXECUTE_ACCESS`.
- CI: actions which still ran on Node.js 16 or 20 were updated, the release type of the release workflow is a dropdown.

## 0.1.4 - 2026-11-29
### Added
- Endpoint scenario `endpoint.element.getElementAccess`: users, groups and documents with shared, nested, hidden,
  conditional and public access, plus two relations, to test which users and groups may do what with an element.

## 0.1.3 - 2026-11-28

## 0.1.2 - 2026-11-23
### Added
- Security scenario `security.hashProperty`: a user with a token, two `Data` nodes and a `Tag` node with their own
  `hash` property, and a `RELATED` relation with a `hash` property, to test that the property is only forbidden on
  tokens in search queries.

## 0.1.1 - 2026-11-23
### Added
- Security scenarios for the API's security hardening:
  - `security.accessGranting`: users with different access (owner, reader, delegate with read and update access,
    stranger) to a document and a group, to test who may create access granting relations.
  - `security.conditionalIndex`: one user with `HAS_READ_ACCESS` relations with each of the conditions `onLabel`,
    `onParentLabel`, `onCreatedByUser` and `onState` (matching and not matching), to test conditional read access in
    collections. Adds the node type `State` and the relation type `HAS_STATE`.
  - `security.tokenExpiration`: active tokens without and with a future `expirationDate`.
  - `security.searchSideChannel`: a victim user with a password hash and a hidden document, and an attacker user.

### Changed
- **BREAKING CHANGE**: Replaced the two `CREATED` relations of the `security.filePermission` scenario with the
  `createdBy` property of the created elements, as the API no longer uses `CREATED` relations.
- `summary.json` now contains the graph structure (`graphStructure.nodeTypes` and `graphStructure.relationTypes`).

## 0.1.0 - 2026-11-21
### Changed
- **BREAKING CHANGE**: Replace UUIDv4 with UUIDsv2a7, closes #.

## 0.0.37 - 2026-10-23
### Added
- Security scenarios `security.relationAccessMatrix.*`: relation access with different combinations of `OWNS` and
  `HAS_x_ACCESS` on the start and end node, directly, through a path and through groups, closes [#79].

## 0.0.36 - 2026-10-14

## 0.0.35 - 2026-10-13

## 0.0.34 - 2026-10-09
### Added
- Add multiple consistency-related scenarios.

## 0.0.33 - 2026-09-26

## 0.0.32 - 2026-09-23
### Added
- Add relation with a file to scenario `security.filePermission`.

### Changed
- Lint JSON files in parallel through new script `lint-json.sh`, usable both locally and in CI.

### Fixed
- Fix file count and duplicate id check in `update-backup.sh`, add check for files without corresponding element.

## 0.0.31 - 2026-09-23

## 0.0.30 - 2026-08-25

## 0.0.29 - 2026-01-06
### Added
- Add files to botanic search example, closes [#62].

### Removed
- Remove inline quote numbers from botanic search example.

## 0.0.28 - 2025-09-24
### Added
- Add scenario `endpoint.element.postElement`, closes [#58].

### Changed
- Improve botanic search example, closes [#59].

## 0.0.27 - 2025-09-08
### Added
- Add botanic search scenario closes [#55].

## 0.0.26 - 2024-11-07
### Changed
- Change license from AGPL 3 to MIT, closes [#52].

## 0.0.25 - 2024-10-12
### Changed
- Extended scenario `general.pagination` to support testing index endpoint pagination, closes [#49].

## 0.0.24 - 2024-03-06
### Added
- Add scenario `general.if-none-match`, closes [#44].
- Add scenario `general.if-match`, closes [#43].

## 0.0.23 - 2024-01-27
### Added
- Add scenarios `general.etag.maximum`, `general.etag.create-node`, `general.etag.create-owns-relation`,
  `general.etag.create-normal-relation`, `general.etag.update-node`, `general.etag.update-owns-relation`,
  `general.etag.update-normal-relation`, `general.etag.delete-node`, `general.etag.delete-owns-relation` and
  `general.etag.delete-normal-relation`, closes [#41].

## 0.0.22 - 2023-12-16
### Fixed
- Fix duplicate OWNS-relation between user `be5d2aa7-5ff8-4ca2-ba03-20a9c10ffdb1` and token
  `ae26e994-7511-4269-929f-01d075cc7c36` within scenario `security.multipleGroups.immediateNodeOwnership`.

## 0.0.21 - 2023-12-16
### Added
- Add scenarios `command.token.revoke.*`, closes [#36].

### Changed
- Remove trigger `pull_request` and `fork` from test CI, closes [#37].

## 0.0.20 - 2023-12-10
### Added
- Add multiple scenarios for missing feature tests, closes [#34].

## 0.0.19 - 2023-12-01

## 0.0.18 - 2023-12-01
### Added
- Add test scenario `security.tokenState`, closes [#31].

### Changed
- All tokens have a new property `state` set to the value `ACTIVE`, required by [#31].

## 0.0.17 - 2023-10-29
### Added
- Add test scenario `security.deleteToken`, closes [#28].

## 0.0.16 - 2023-10-28
### Changed
- Hotfix due to duplicate email conflict, references [#24].

## 0.0.15 - 2023-10-28
### Changed
- Hotfix due to duplicate id issue, references [#24].

## 0.0.14 - 2023-10-28
### Added
- Add test scenario `general.ownershipModel`, closes [#24].

### Changed
- Update readme.

## 0.0.13 - 2023-10-06
### Changed
- Change email TLD from .de to .dev, closes [#14].
- Replace legacy property name "test" with "scenario", closes [#20].

## 0.0.12 - 2023-09-29
### Added
- Add scenario `general.anonymousUser`, closes [#18].

## 0.0.11 - 2023-09-29
### Added
- Add test scenario `endpoint.user.changePassword`, closes [#13].
- Add `cytopia/jsonlint` to CI to verify JSON files, closes [#16].

### Changed
- Add newline to all JSON files.

## 0.0.10 - 2023-09-26
### Added
- Add test scenario `security.edgeCase.tokenWithNoOwner` and `security.edgeCase.tokenWithTwoOwners`, closes [#10].

### Fixed
- Fix test scenario `security.edgeCase.tokenWithTwoOwners`, token no longer own data element.

## 0.0.9 - 2023-09-14
### Changed
- Add token file back for test `endpoint.user.postToken`.
- **Switch license to GPL-3.0-only.**

## 0.0.8 - 2023-09-08
### Added
- Add password hash to user `user@postToken.user.endpoint.localhost.de` in scenario `endpoint.user.postToken`. Fixes [#6].

## 0.0.7 - 2023-09-03
### Added
- Add test scenario `endpoint.user.postToken` for [Ember Nexus API #49: HTTP POST /token - PostTokenController](https://github.com/ember-nexus/api/issues/49).
- Add test scenario `endpoint.user.deleteToken` for [Ember Nexus API #65: HTTP DELETE /token - DeleteTokenController](https://github.com/ember-nexus/api/issues/65).
- Add test scenario `endpoint.user.getToken` for [Ember Nexus API #72: HTTP GET /token - GetTokenController](https://github.com/ember-nexus/api/issues/72).

### Changed
- Refactor folder structure.

## 0.0.6 - 2023-07-04
### Fixed
- Resolved UUID conflict.

## 0.0.5 - 2023-07-04
### Changed
- Improved frontend demo dataset.

## 0.0.4 - 2023-07-02
### Added
- Add frontend demo dataset.

## 0.0.3 - 2023-07-01
### Added
- Add empty file folder for future features.

## 0.0.2 - 2023-06-30

## 0.0.1 - 2023-06-28
### Added
- Initial commit, extracted backup from https://github.com/ember-nexus/api .
- Change backup structure, replace numbered format with full text identifiers.
- Add pagination data set.
