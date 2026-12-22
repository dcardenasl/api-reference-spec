# API reference spec

OpenAPI contract of the API (`openapi/`) and its black-box conformance suite (`conformance/`).

- `sh conformance/run.sh <base-url>`: lints the contract and runs the Hurl scenarios against a running API.
- `sh conformance/coverage.sh`: checks that every operation of the contract has a scenario and every scenario marker
  names an operation (26/26). See [conformance/README.md](conformance/README.md).
