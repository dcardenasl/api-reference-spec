# ADR 0003: Benchmark method for the reference implementations

## Status

Accepted, 2026-12-27. Amended the same day: how the connection pool rule applies to each implementation.

## Context

The comparison publishes latency, throughput and memory figures for three implementations. Figures taken under
different conditions, or without their conditions, mislead readers and cannot be reproduced.

## Decision

- Each implementation runs from its own production image, at a published tag, on the same Docker host.
- Same limits for every run: 2 CPUs and 1 GB for the API (worker included), 1 CPU and 1 GB for PostgreSQL 19, 1 CPU
  for the k6 load generator. Spring Boot and NestJS get the same database connection pool size, through
  `DB_POOL_SIZE` (Spring Boot through its Hikari variable). Laravel on FrankenPHP in classic mode has no connection
  pool: each request opens its own connection, and the pool value recorded in a Laravel result does not apply to it.
  The report states this difference.
- Each framework uses its documented production setup, with no tuning aimed at the benchmark. Laravel runs on
  FrankenPHP in classic mode (no Octane), and the report says so.
- The database is recreated and seeded through the API before each scenario.
- Each scenario runs five times with a 20 second warm-up and 60 seconds measured, at a fixed request rate for latency
  and at fixed concurrency for throughput. The report gives the median and the spread, and the order of the
  implementations rotates.
- A run with unexpected HTTP errors is discarded. If the coefficient of variation is above 15%, the result is reported
  as inconclusive.
- Raw results, scripts, versions and hardware are committed. There is no overall ranking.

## Consequences

- Figures are only comparable with each other, on that machine.
- Login is dominated by each framework's password hashing parameters, which are reported next to it.
- A full campaign is long, so it runs one implementation and one scenario per command.
