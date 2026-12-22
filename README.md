# API reference spec

OpenAPI contract of a small catalog API and a black-box conformance suite that any implementation can run against
itself. The goal is to build the same API in several frameworks and compare them against one neutral contract.

- `openapi/`: the OpenAPI 3.1 contract, split by area (auth, users, catalog, audit, jobs).
- `conformance/`: Hurl scenarios and scripts that lint the contract and check a running API.
- `docs/dominio.md`: the domain (entities, roles, business rules, audit trail, asynchronous export).
- `docs/implementar.md`: how to implement a reference and declare which spec version it passes.

## Reference implementations

| Framework | Status |
| --- | --- |
| Spring Boot | planned |
| NestJS | planned |
| Laravel | planned |

## Validating the contract and running the suite

- `sh conformance/lint.sh`: lints the contract with Spectral (needs `npx`).
- `sh conformance/run.sh <base-url>`: lints the contract and runs the Hurl scenarios against a running API. It needs
  `ADMIN_EMAIL` and `ADMIN_PASSWORD` in the environment; `sh conformance/run.sh --lint` only lints.
- `sh conformance/coverage.sh`: checks that every operation of the contract has a scenario and every scenario marker
  names an operation (26/26). See [conformance/README.md](conformance/README.md).

## Status

The contract and the suite are written and their structure is checked by scripts that need no running API. The suite
has not yet been run against any implementation, so it is not known whether the scenarios behave correctly against a
real server. No reference implementation exists yet; all three are planned.

## License

MIT.
