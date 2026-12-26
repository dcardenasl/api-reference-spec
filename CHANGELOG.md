# Changelog

All notable changes to this project are documented here.
Format based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), versioning follows [SemVer](https://semver.org/).

## [Unreleased]

### Changed
- Category and product names are measured and stored after trimming whitespace: a blank name answers 422, a padded name at the maximum length is accepted, and a padded duplicate category name answers 409.
- `updateUser` and `deleteUser` answer 409 rather than leave no last active admin, concurrent requests included.
- CSV export: in text columns a value starting with `=`, `+`, `-`, `@`, tab or CR gets a leading single quote, so spreadsheets do not run it as a formula.
- A text value with U+0000, in a stored body field or in `q`, answers 422 `invalid_format`.

### Fixed
- Conformance suite: assertions on filtered `errors` paths now compare the single scalar match Hurl returns (`==`, `exists`, `not exists`) instead of list operators (`includes`, `count`).

## [0.1.0] - 2026-12-22

Closed locally; not published.

### Added
- OpenAPI 3.1 contract with 26 operations: health, auth, users, categories, products, asynchronous exports and audit.
- Domain description and implementer guide.
- Black-box conformance suite in Hurl, with a single entry script and a contract coverage check. It has not been run
  against any implementation yet.
- Spectral ruleset and lint script covering the root contract and every area file.
- Accepted decision records for the contract conventions and the conformance suite.
- MIT license.
