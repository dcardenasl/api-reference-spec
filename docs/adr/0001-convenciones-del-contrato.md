# ADR 0001: Common conventions of the contract

## Status

Accepted, 2026-12-22

## Context

Three implementations in different frameworks must be interchangeable behind the same HTTP contract. Without fixed
conventions for errors, pagination, identifiers and authentication, each one would diverge and the comparison would
lose its meaning.

## Decision

- Errors are `application/problem+json` (RFC 9457), with an `errors[]` entry per field on validation failures (422).
- Pagination uses `page` and `per_page`, with `meta` (`page`, `per_page`, `total`, `total_pages`) and `links`.
  Ordering uses `sort` and search uses `q`.
- Identifiers are UUID v4.
- The prefix is `/api/v1` and the contract is OpenAPI 3.1 split into files under `openapi/`.
- Auth uses a short-lived JWT access token and an opaque refresh token rotated on every use. Reusing a refresh token
  that was already rotated revokes its whole chain. There are two roles, `admin` and `user`, in the `role` claim.
- Token lifetimes are fixed as defaults: access token 15 minutes (900 seconds) and refresh token 7 days (604800
  seconds). Each implementation must accept them as configuration.
- Configuration is read from environment variables: `DATABASE_URL`, `JWT_SECRET` (at least 32 characters),
  `ACCESS_TOKEN_TTL_SECONDS` (default 900), `REFRESH_TOKEN_TTL_SECONDS` (default 604800), `ADMIN_EMAIL` and
  `ADMIN_PASSWORD`. At startup, if no user exists, an admin is created from `ADMIN_EMAIL` and `ADMIN_PASSWORD`; this is
  idempotent and never overwrites an existing user. This is an operational contract for the references, not an
  endpoint.
- The spec carries its own SemVer and each reference declares which version it passes.

## Consequences

- Each reference must emit Problem Details even if its framework ships another error format by default.
- Offset pagination is simple to test, at the cost of less scalability than a cursor.
- Changing a convention after the first reference forces changes in all three, so the conventions are frozen when
  v0.1 closes.
- Lifetimes are configuration: the suite does not depend on them.
