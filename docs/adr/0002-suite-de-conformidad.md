# ADR 0002: Conformance suite with Hurl and Spectral

## Status

Accepted, 2026-12-22

## Context

The spec is only useful if each reference can prove that it complies with one reproducible command, without tying the
repository to any language used by the implementations.

## Decision

- Scenarios are written in Hurl, one file per area, and run over HTTP against a `BASE_URL`.
- Spectral validates the OpenAPI with rules owned by this repository.
- `conformance/run.sh <BASE_URL>` runs the lint and the scenarios, exits non-zero on failure and needs no preloaded
  data: the suite creates its own and receives the first admin through environment variables.
- The suite does not use a stateful mock server.

## Consequences

- Scenarios are readable on GitHub and neutral to the stack.
- Hurl expresses sequential flows and captures well, but it does not do property-based testing: random cases are out
  of scope.
- Without an implementation, the suite is only verified for syntax. Real verification remains a gate until the first
  reference (v0.2).
