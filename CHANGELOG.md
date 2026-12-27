# Changelog

All notable changes to this project are documented here.
Format based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), versioning follows [SemVer](https://semver.org/).

## [Unreleased]

## [0.2.0] - 2026-12-27

### Added
- Comparison of the Spring Boot, NestJS and Laravel references by layer, with measurements and their limits (`docs/comparison.md`), and the decision record of the benchmark method.
- Benchmark harness with k6 (`benchmarks/`) and static metrics script, with the raw results.
- Conformance scenarios for the rules listed under Changed.

### Changed
- Only names are trimmed: `description` is stored as sent and a `sku` with surrounding whitespace is `invalid_format`.
- Body `category_id`: a value that is not a UUID is `invalid_format`, an unknown one is `unknown_reference`, and on creation an absent, null or empty value is `required`.
- The search parameter `q` takes at most 200 characters; 201 or more answers 422 `too_long`.
- An unknown refresh token answers 401, a malformed login email is `invalid_format`, and `WWW-Authenticate` is exactly `Bearer` on every 401.

## [0.1.0] - 2026-12-26

### Added
- OpenAPI 3.1 contract with 26 operations: health, auth, users, categories, products, asynchronous exports and audit.
- Domain description and implementer guide.
- Black-box conformance suite in Hurl, with a single entry script and a contract coverage check. The three reference
  implementations (Spring Boot, NestJS and Laravel) run it; their results are recorded in each implementation's
  verification document.
- Spectral ruleset and lint script covering the root contract and every area file.
- Accepted decision records for the contract conventions and the conformance suite.
- Quality workflow on pull requests to `main`, and release workflow on `v*` tags (and by hand with a tag input) that
  creates the GitHub Release with the notes of this changelog.
- MIT license.

### Changed
- Category and product names are measured and stored after trimming whitespace: a blank name answers 422, a padded name at the maximum length is accepted, and a padded duplicate category name answers 409.
- `updateUser` and `deleteUser` answer 409 rather than leave no last active admin, concurrent requests included.
- CSV export: in text columns a value starting with `=`, `+`, `-`, `@`, tab or CR gets a leading single quote, so spreadsheets do not run it as a formula.
- A text value with U+0000, in a stored body field or in `q`, answers 422 `invalid_format`.

### Fixed
- Conformance suite: assertions on filtered `errors` paths now compare the single scalar match Hurl returns (`==`, `exists`, `not exists`) instead of list operators (`includes`, `count`).
