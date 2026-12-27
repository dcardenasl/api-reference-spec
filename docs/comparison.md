# Comparison of the three reference implementations

Spring Boot, NestJS and Laravel implement the same [OpenAPI contract](../openapi/) and pass the same
[conformance suite](../conformance/README.md). This document compares how each one is built and what was measured on one
machine. It describes trade-offs and names no winner: the figures are valid for that machine and those limits only.

## Decisions by layer

Each cell links to the ADR or file of the app at its `v0.2.0` tag. "Not an ADR" means the choice is in the code and has
no decision record.

| Layer | Spring Boot | NestJS | Laravel |
|---|---|---|---|
| Layout and layer rule (controller, service, repository) | [ADR 0001](https://github.com/dcardenasl/api-reference-springboot/blob/v0.2.0/docs/adr/0001-package-layout.md): packages by feature, rule enforced by ArchUnit | [ADR 0002](https://github.com/dcardenasl/api-reference-nestjs/blob/v0.2.0/docs/adr/0002-layer-rule.md): rule enforced by dependency-cruiser | [ADR 0001](https://github.com/dcardenasl/api-reference-laravel/blob/v0.2.0/docs/adr/0001-layer-rule.md): rule enforced by Deptrac and an architecture test |
| Controller | [`AuditController`](https://github.com/dcardenasl/api-reference-springboot/blob/v0.2.0/src/main/java/com/dcardenasl/apireference/audit/AuditController.java) (not an ADR) | [`audit.controller.ts`](https://github.com/dcardenasl/api-reference-nestjs/blob/v0.2.0/src/audit/audit.controller.ts) (not an ADR) | [`AuditController`](https://github.com/dcardenasl/api-reference-laravel/blob/v0.2.0/app/Features/Audit/AuditController.php) (not an ADR) |
| DTO and validation | Java records and manual mapping, in [ADR 0001](https://github.com/dcardenasl/api-reference-springboot/blob/v0.2.0/docs/adr/0001-package-layout.md) | [`validation.ts`](https://github.com/dcardenasl/api-reference-nestjs/blob/v0.2.0/src/common/validation.ts) (not an ADR) | [ADR 0004](https://github.com/dcardenasl/api-reference-laravel/blob/v0.2.0/docs/adr/0004-strict-validation.md): strict form requests |
| Service | [`AuditService`](https://github.com/dcardenasl/api-reference-springboot/blob/v0.2.0/src/main/java/com/dcardenasl/apireference/audit/AuditService.java) (not an ADR) | [`audit.service.ts`](https://github.com/dcardenasl/api-reference-nestjs/blob/v0.2.0/src/audit/audit.service.ts) (not an ADR) | [`AuditService`](https://github.com/dcardenasl/api-reference-laravel/blob/v0.2.0/app/Features/Audit/AuditService.php) (not an ADR) |
| Repository and data access | [`AuditEntryRepository`](https://github.com/dcardenasl/api-reference-springboot/blob/v0.2.0/src/main/java/com/dcardenasl/apireference/audit/AuditEntryRepository.java) (not an ADR) | [ADR 0001](https://github.com/dcardenasl/api-reference-nestjs/blob/v0.2.0/docs/adr/0001-use-prisma.md): Prisma 7 | [`AuditRepository`](https://github.com/dcardenasl/api-reference-laravel/blob/v0.2.0/app/Features/Audit/AuditRepository.php) on Illuminate Database (not an ADR) |
| Audit trail | [`AuditService`](https://github.com/dcardenasl/api-reference-springboot/blob/v0.2.0/src/main/java/com/dcardenasl/apireference/audit/AuditService.java) feature (not an ADR) | [`audit.repository.ts`](https://github.com/dcardenasl/api-reference-nestjs/blob/v0.2.0/src/audit/audit.repository.ts) feature (not an ADR) | [`AuditRepository`](https://github.com/dcardenasl/api-reference-laravel/blob/v0.2.0/app/Features/Audit/AuditRepository.php) feature (not an ADR) |
| Queue and worker | [ADR 0002](https://github.com/dcardenasl/api-reference-springboot/blob/v0.2.0/docs/adr/0002-postgresql-job-queue.md): `@Scheduled` worker in the API process | [ADR 0003](https://github.com/dcardenasl/api-reference-nestjs/blob/v0.2.0/docs/adr/0003-job-queue-in-postgresql.md): `@nestjs/schedule` worker | [ADR 0002](https://github.com/dcardenasl/api-reference-laravel/blob/v0.2.0/docs/adr/0002-queue.md): Laravel `database` queue, separate worker process |
| Tokens | [ADR 0003](https://github.com/dcardenasl/api-reference-springboot/blob/v0.2.0/docs/adr/0003-jwt-refresh-rotation.md): HS256, BCrypt | [ADR 0004](https://github.com/dcardenasl/api-reference-nestjs/blob/v0.2.0/docs/adr/0004-token-design.md): HS256, argon2id | [ADR 0003](https://github.com/dcardenasl/api-reference-laravel/blob/v0.2.0/docs/adr/0003-token-design.md): HS256, Argon2id |
| Errors | [`GlobalExceptionHandler`](https://github.com/dcardenasl/api-reference-springboot/blob/v0.2.0/src/main/java/com/dcardenasl/apireference/common/error/GlobalExceptionHandler.java) (not an ADR) | [`problem.ts`](https://github.com/dcardenasl/api-reference-nestjs/blob/v0.2.0/src/common/problem.ts) (not an ADR) | [`ProblemDetails`](https://github.com/dcardenasl/api-reference-laravel/blob/v0.2.0/app/Common/ProblemDetails.php) (not an ADR) |

What the table shows:

- The three keep controllers away from data access and let a feature reach another only through its service. Each
  enforces it with a different tool.
- The three keep the queue in a PostgreSQL table and claim work without a broker. Spring Boot and NestJS run the worker
  in the API process; Laravel runs it as a separate process, which in the measurement shares the API container limits.
- All three store only the hash of the refresh token and revoke the whole family when a used token comes back. They
  differ in the password hash: BCrypt in Spring Boot, argon2id in the other two.
- One behaviour differs even though all three pass the suite: NestJS trims the spaces around `q` before checking its
  length and searching; Spring Boot and Laravel use it as received. The contract does not say which is right and the
  conformance suite does not test it.

## Measurements

The method is [ADR 0003](adr/0003-benchmark-method.md). The raw results, the scripts and the versions are in
[`benchmarks/`](../benchmarks/); each result file records in `spec_sha` the commit of the harness that produced it. The
tables below are produced by [`benchmarks/report.sh`](../benchmarks/report.sh) from
`benchmarks/results/`, and a check compares them with its output byte by byte. The static metrics come from
[`benchmarks/metrics.sh`](../benchmarks/metrics.sh), run on each tag and saved in `benchmarks/results/metrics.txt`.

CV is the coefficient of variation of the five runs. Above 15% the result is inconclusive and its median is not shown,
because it cannot support a comparison.

<!-- report:begin -->
#### What was measured

| App | Tag | Commit |
|---|---|---|
| Spring Boot | `v0.2.0` | `33c994bc2ed7ec1b2006965e6f81995b7663880b` |
| NestJS | `v0.2.0` | `8ecb8afbb7b1523866a0f535035fdc5f548c23ec` |
| Laravel | `v0.2.0` | `16071bada4ff71a061c9c16ceaf0fcafea1df526` |

Machine: Apple M1 Pro, Darwin 25.3.0 arm64, Docker 20.10.24 with 4 CPUs and 7.7 GiB. k6 v2.4.0 (commit/dd9395906d, go1.27.3, linux/arm64), postgres:19. Limits per run: API 2 CPUs and 1G, database 1 CPU and 1G, load generator 1 CPU, pool size 10 (not applicable to Laravel). Each scenario: 5 runs, 20 s warm-up and 60 s measured, 20 virtual users.

#### Static metrics

| Metric | Spring Boot | NestJS | Laravel |
|---|---|---|---|
| Application lines | 3554 | 3560 | 2772 |
| Test lines | 4374 | 5015 | 3249 |
| Tests | 251 | 260 | 197 |
| Direct dependencies | 20 | 13 | 2 |
| Quality gates | spotless,archunit | oxlint,dependency-cruiser,prettier,tsc | pint,phpstan,larastan,deptrac |

#### Throughput at fixed concurrency (requests per second, median)

| Scenario | Spring Boot | NestJS | Laravel |
|---|---|---|---|
| Health | 15014 (CV 3%) | 14943 (CV 1%) | 1512 (CV 3%) |
| Product list | 2556 (CV 4%) | 2156 (CV 5%) | 80.2 (CV 1%) |
| Product creation | inconclusive (CV 42%) | inconclusive (CV 22%) | inconclusive (CV 23%) |
| Login | 22.1 (CV 2%) | 10.2 (CV 6%) | 8.05 (CV 5%) |

#### Latency at fixed rate (p95 in ms, median)

| Scenario | Spring Boot | NestJS | Laravel |
|---|---|---|---|
| Health (750 requests/s) | inconclusive (CV 61%) | inconclusive (CV 84%) | inconclusive (CV 133%) |
| Product list (40 requests/s) | inconclusive (CV 46%) | inconclusive (CV 73%) | inconclusive (CV 76%) |
| Product creation (35 requests/s) | inconclusive (CV 79%) | inconclusive (CV 57%) | inconclusive (CV 78%) |
| Login (4 requests/s) | 95.7 (CV 7%) | inconclusive (CV 22%) | inconclusive (CV 16%) |

#### Other figures (median, with minimum and maximum)

| Figure | Spring Boot | NestJS | Laravel |
|---|---|---|---|
| Image size (MB) | 419 | 861 | 655 |
| Cold start (s) | 5.72 (5.49 to 6.13) | 3.30 (2.81 to 3.37) | 3.21 (1.48 to 3.33) |
| Memory at rest (MiB) | 305 (305 to 305) | 77 (76 to 78) | 69 (69 to 69) |
| Memory under load (MiB) | 360 (352 to 365) | 116 (116 to 121) | 81 (80 to 82) |
| Export of 1000 products (s) | 0.83 (0.52 to 0.91) | 0.70 (0.12 to 0.77) | 3.00 (3.00 to 3.00) |
<!-- report:end -->

## Limits of the measurement

- One laptop with Docker, in normal use. Two unrelated containers were running during the campaign and the system load
  was not recorded, so the cause of the variation is unknown. The figures are relative to that machine.
- Most latency results at a fixed rate are inconclusive: their variation is above 15%. Product creation is
  inconclusive in every throughput cell. Only the cells with a number can be read.
- Health is almost the same for Spring Boot and NestJS near 15000 requests per second. The load generator, limited to 1
  CPU, may be the limit; this was not checked.
- With Laravel on the product list, PostgreSQL used 100% of its CPU in one sample. Laravel opens a connection per
  request (FrankenPHP in classic mode, no Octane, so there is no pool); that this is the cause was not checked.
- Login is dominated by the password hashing parameters of each app, which differ, so its figures do not compare the
  frameworks.
- Cold start ends at the first `200` from `/health`. The Laravel worker starts later; in the other two it is in the API
  process. The cold start of NestJS and Laravel varied between passes, for a cause not checked.
- The Laravel export duration has a resolution of one second and includes the queue polling wait, which differs in each
  app.
- Memory is sampled with `docker stats`: 5 samples at rest and 8 under the product list at 40 requests per second, a
  load all three sustain.
- Each fixed request rate is half the median throughput of the app with the lowest throughput in that scenario, so it does not stress the others.
- Static metrics count non-blank lines and test patterns, not quality. The quality gates are the tools found in the
  build files, not their strictness. They were taken from the tags; the NestJS count excludes the generated client,
  which is not committed.
- Every figure comes from one machine and one campaign. There is no overall ranking, and none should be inferred.
