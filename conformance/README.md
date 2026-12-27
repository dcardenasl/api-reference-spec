# Conformance suite

Black-box checks of an implementation of the API against the OpenAPI contract in `openapi/`.

- `lint.sh`: lints the contract with Spectral (it needs `npx`).
- `hurl/*.hurl`: scenario files, one per area. Each marks the operation it covers with `# op: <operationId>`, signs in as
  the initial admin, creates its own data and does not depend on the other files.
- `run.sh`: single entry point. It lints the contract, checks the API health with `curl` and runs every scenario file
  with [Hurl](https://hurl.dev).
- `acceptance/`: checks of the suite itself; they need no running API.

## Running

```sh
export ADMIN_EMAIL=admin@example.com
export ADMIN_PASSWORD=...          # never printed by run.sh
sh conformance/run.sh http://localhost:8080
```

Only the contract lint, without an API or credentials:

```sh
sh conformance/run.sh --lint
```

`run.sh` lints first, then polls `BASE_URL/api/v1/health` with `curl` (30 tries, one second apart), then runs each
`conformance/hurl/*.hurl` with `hurl --test`, always running all files. It ends with a summary such as
`run: 4 passed, 1 failed`.

### Environment

| Variable | Meaning |
| --- | --- |
| `ADMIN_EMAIL` | Email of the initial admin (required unless `--lint`). |
| `ADMIN_PASSWORD` | Password of the initial admin (required unless `--lint`). |
| `HURL_BIN` | Hurl executable (default `hurl`). |
| `HEALTH_RETRIES` | Number of health checks (default 30). |

### Exit codes

| Exit code | Meaning |
| --- | --- |
| 0 | Lint and all scenarios passed (or `--help`). |
| 1 | The lint or at least one scenario failed. |
| 2 | Usage error: bad arguments or missing `ADMIN_EMAIL` / `ADMIN_PASSWORD`. |
| 3 | Hurl is not available. |
| 4 | The API did not become healthy. |

## Coverage

`coverage.sh` compares the `operationId` values of `openapi/*.yaml` with the `# op: <operationId>` markers of
`hurl/*.hurl`. It needs no running API and no credentials:

```sh
sh conformance/coverage.sh
```

It prints `coverage: 26/26 operations have a scenario` and exits 0 when they match. Otherwise it names each operation
without a scenario, each marker without an operation and each `operationId` that is duplicated in the contract, and exits 1.
Several scenarios may carry the same marker; only the contract must keep each `operationId` unique. `--help` shows the usage; exit code 2 is a usage
error.

## Protected operations

Every operation except `healthCheck`, `login` and `refreshToken` requires a bearer token. `hurl/auth.hurl` sends each of
these 23 without a token and expects `401`, `Content-Type: application/problem+json` and `WWW-Authenticate: Bearer`,
with one `# op:` marker per request:

| Area | Operations |
| --- | --- |
| Auth | `logout` |
| Users | `listUsers`, `createUser`, `getUser`, `updateUser`, `deleteUser`, `getCurrentUser`, `updateCurrentUser` |
| Categories | `listCategories`, `createCategory`, `getCategory`, `updateCategory`, `deleteCategory` |
| Products | `listProducts`, `createProduct`, `getProduct`, `updateProduct`, `deleteProduct`, `createProductExport` |
| Jobs | `getJob`, `getJobResult` |
| Audit | `listAuditEntries`, `getAuditEntry` |

`sh conformance/acceptance/ars-13.sh c15` checks that each of them has such a block in `auth.hurl`.
