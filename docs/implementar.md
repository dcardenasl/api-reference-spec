# Implementing a reference

This guide is for whoever builds a reference implementation of the API in a framework. The contract in `openapi/` and
the rules in [dominio.md](dominio.md) are authoritative; the conformance suite is the exam.

## Suggested structure

Keep one layer per concern so that the three references stay comparable:

- **HTTP layer (Controller):** routing, authentication, role checks, status codes and `Location` headers. No business
  rules here. Map every error to `application/problem+json`.
- **DTO:** request and response shapes. Reject unknown fields (422 `unknown_field`) and never return or log passwords.
- **Service:** business rules, validation beyond shape, token rotation and the conflict rules of the domain.
- **Repository:** persistence behind the service, using the database given by `DATABASE_URL`.
- **Audit:** every create, update and delete of categories, products and users writes an append-only entry in the same
  unit of work as the write. There are no write routes over the audit.
- **Queue:** the product export runs asynchronously (a queue or a worker, your choice). Jobs only move forward:
  `pending`, `running`, then `succeeded` or `failed`.

## Configuration

Every implementation must accept these environment variables:

| Variable | Meaning |
| --- | --- |
| `DATABASE_URL` | Connection string of the database. |
| `JWT_SECRET` | Signing secret, at least 32 characters. |
| `ACCESS_TOKEN_TTL_SECONDS` | Access token lifetime, default 900. |
| `REFRESH_TOKEN_TTL_SECONDS` | Refresh token lifetime, default 604800. |
| `ADMIN_EMAIL` | Email of the first admin. |
| `ADMIN_PASSWORD` | Password of the first admin. |

At startup, if no user exists, create an admin from `ADMIN_EMAIL` and `ADMIN_PASSWORD`. It must be idempotent and
must never overwrite an existing user. See [ADR 0001](adr/0001-convenciones-del-contrato.md).

## Conformance checklist: the 26 operations

Tick each operation once its scenario passes. Operation names are the `operationId` values of the contract.

- Health and auth
  - [ ] `healthCheck`
  - [ ] `login`
  - [ ] `refreshToken`
  - [ ] `logout`
- Users (admin manages users; any user reads and updates their own account)
  - [ ] `listUsers`
  - [ ] `createUser`
  - [ ] `getCurrentUser`
  - [ ] `updateCurrentUser`
  - [ ] `getUser`
  - [ ] `updateUser`
  - [ ] `deleteUser`
- Categories
  - [ ] `listCategories`
  - [ ] `createCategory`
  - [ ] `getCategory`
  - [ ] `updateCategory`
  - [ ] `deleteCategory`
- Products
  - [ ] `listProducts`
  - [ ] `createProduct`
  - [ ] `getProduct`
  - [ ] `updateProduct`
  - [ ] `deleteProduct`
- Export jobs
  - [ ] `createProductExport`
  - [ ] `getJob`
  - [ ] `getJobResult`
- Audit (admin only)
  - [ ] `listAuditEntries`
  - [ ] `getAuditEntry`

## Running the suite

Start your API with the variables above, then:

```sh
export ADMIN_EMAIL=admin@example.test
export ADMIN_PASSWORD=...
sh conformance/run.sh http://localhost:8080
```

`sh conformance/coverage.sh` confirms that the contract and the scenarios still match. Details are in
[conformance/README.md](../conformance/README.md).

## Declaring the spec version you pass

When `run.sh` passes against your API, state it in your own README with a line such as
`Passes api-reference-spec v0.1.0` or a badge with the same text. Say the spec version, not a date, and update it
only after a fresh passing run.
