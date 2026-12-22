# api-reference-spec: Tareas

Contiene las colas activas y las colas preparadas para versiones planificadas. Lo completado vive en [ARCHIVES.md](ARCHIVES.md).
Reglas en el [protocolo de trabajo](docs/protocols/protocolo-trabajo.md).

## Siguiente paso

Preparar el plan de la versión v0.1 en `docs/plan/`.

## Cola activa

Aún no hay una versión en curso.

### v0.1: especificación y suite de conformidad

- [~] **ARS-1: Documento de dominio.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: nada. Archivos: `docs/dominio.md`. Aceptación: (1) el documento define entidades, campos, reglas y los roles admin y user. Pruebas: `grep -q 'admin' docs/dominio.md && grep -q 'audit' docs/dominio.md`. → `docs(domain): define entities rules and roles [ARS-1]`
- [~] **ARS-1-S: Sucesora de ARS-1.** Carril S. Aprobada por David; parte del último commit de ARS-1 y completa lo que quedó pendiente. Archivos: `docs/dominio.md`. Aceptación: (1) docs/dominio.md defines the 7 sections, the 5 entities (User, Category, Product, AuditEntry, Job) as subsections, the admin and user permissions, price_cents and actor_id. Pruebas: `test "$(grep -c '^## ' docs/dominio.md)" = 7`, `for e in User Category Product AuditEntry Job; do grep -q "^### $e$" docs/dominio.md || exit 1; done`, `sed -n '/^## Roles and permissions/,/^## Business rules/p' docs/dominio.md | grep -q '`admin`'`, `sed -n '/^## Roles and permissions/,/^## Business rules/p' docs/dominio.md | grep -q '`user`'`, `grep -q 'price_cents' docs/dominio.md && grep -q 'actor_id' docs/dominio.md`. → `docs: complete the remaining criterion of ars-1 [ARS-1-S]`
- [ ] **ARS-2: OpenAPI comunes, auth y usuarios.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-1. Archivos: `openapi/openapi.yaml`, `openapi/common.yaml`, `openapi/auth.yaml`, `openapi/users.yaml`. Aceptación: (1) el contrato de auth y usuarios es OpenAPI 3.1 válido y usa Problem Details. Pruebas: `npx --yes @stoplight/spectral-cli lint openapi/openapi.yaml`. → `feat(openapi): add common components auth and users [ARS-2]`
- [ ] **ARS-3: OpenAPI categorías y productos.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-2. Archivos: `openapi/catalog.yaml`. Aceptación: (1) categorías y productos con filtros, orden y paginación validan contra Spectral. Pruebas: `npx --yes @stoplight/spectral-cli lint openapi/openapi.yaml`. → `feat(openapi): add categories and products [ARS-3]`
- [ ] **ARS-4: OpenAPI auditoría y exportación.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-2. Archivos: `openapi/audit.yaml`, `openapi/jobs.yaml`. Aceptación: (1) auditoría de solo lectura y exportación asíncrona validan contra Spectral. Pruebas: `npx --yes @stoplight/spectral-cli lint openapi/openapi.yaml`. → `feat(openapi): add audit entries and async exports [ARS-4]`
- [ ] **ARS-5: Reglas Spectral y lint.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-3, ARS-4. Archivos: `.spectral.yaml`, `conformance/lint.sh`. Aceptación: (1) el script de lint falla con un contrato inválido y pasa con el vigente. Pruebas: `sh conformance/lint.sh`. → `feat(conformance): add spectral rules and lint script [ARS-5]`
- [ ] **ARS-6: Escenarios Hurl de auth.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-2. Archivos: `conformance/hurl/auth.hurl`. Aceptación: (1) los escenarios de login, rotación de refresh y logout tienen sintaxis Hurl válida. Pruebas: `hurlfmt --check conformance/hurl/auth.hurl`. → `test(conformance): add auth scenarios [ARS-6]`
- [ ] **ARS-7: Escenarios Hurl de RBAC y usuarios.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-2. Archivos: `conformance/hurl/rbac.hurl`. Aceptación: (1) los escenarios de roles y usuarios tienen sintaxis Hurl válida. Pruebas: `hurlfmt --check conformance/hurl/rbac.hurl`. → `test(conformance): add rbac scenarios [ARS-7]`
- [ ] **ARS-8: Escenarios Hurl de catálogo.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-3. Archivos: `conformance/hurl/catalogo.hurl`. Aceptación: (1) los escenarios de catálogo, paginación y errores tienen sintaxis Hurl válida. Pruebas: `hurlfmt --check conformance/hurl/catalogo.hurl`. → `test(conformance): add catalog scenarios [ARS-8]`
- [ ] **ARS-9: Escenarios Hurl de auditoría y exportación.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-4. Archivos: `conformance/hurl/auditoria.hurl`, `conformance/hurl/exportacion.hurl`. Aceptación: (1) los escenarios de auditoría y exportación tienen sintaxis Hurl válida. Pruebas: `hurlfmt --check conformance/hurl/auditoria.hurl conformance/hurl/exportacion.hurl`. → `test(conformance): add audit and export scenarios [ARS-9]`
- [ ] **ARS-10: Script run.sh de la suite.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-5, ARS-6, ARS-7, ARS-8, ARS-9. Archivos: `conformance/run.sh`, `conformance/README.md`. Aceptación: (1) un solo script ejecuta lint y escenarios contra una BASE_URL y documenta su uso. Pruebas: `sh conformance/run.sh --help`. → `feat(conformance): add single entry script [ARS-10]`
- [ ] **ARS-11: README, ADR aceptados y guía para implementar.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-10. Archivos: `README.md`, `docs/adr/0001-convenciones-del-contrato.md`, `docs/adr/0002-suite-de-conformidad.md`, `docs/implementar.md`. Aceptación: (1) README y guía existen y los dos ADR figuran como Accepted. Pruebas: `test -f README.md && test -f docs/implementar.md && grep -q 'Accepted' docs/adr/0001-convenciones-del-contrato.md && grep -q 'Accepted' docs/adr/0002-suite-de-conformidad.md`. → `docs(readme): document spec and implementer guide [ARS-11]`
- [ ] **ARS-12: Script de cobertura contrato contra escenarios.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-10. Archivos: `conformance/coverage.sh`, `conformance/README.md`, `README.md`. Aceptación: (1) el script lista los operationId sin escenario y los `# op:` sin operación, y falla con código 1. Pruebas: `sh conformance/coverage.sh --help`. (2) con contrato y escenarios completos imprime la cobertura 26/26 y sale 0. Pruebas: `sh conformance/coverage.sh`. → `feat(conformance): add contract to scenario coverage check [ARS-12]`
- [ ] **ARS-2-R: OpenAPI comunes, auth y usuarios.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-1-V. Archivos: `.spectral.yaml`, `openapi/openapi.yaml`, `openapi/common.yaml`, `openapi/auth.yaml`, `openapi/users.yaml`. Aceptación: (1) The contract is OpenAPI 3.1 with the 11 health, auth and users operationIds, the shared Problem Details schemas, bearerAuth and api/v1 paths, and passes spectral:oas with zero warnings. Pruebas: `sh conformance/acceptance/ars-2.sh`, `npx --yes @stoplight/spectral-cli@6 lint --fail-severity warn openapi/openapi.yaml`. → `feat(openapi): add common components auth and users [ARS-2-R]`
- [ ] **ARS-3-R: OpenAPI categorías y productos.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-2-R. Archivos: `openapi/catalog.yaml`, `openapi/openapi.yaml`. Aceptación: (1) The catalog defines the 10 category and product operationIds and 8 schemas, integer price_cents, the listProducts filters, sort defaults and Location header, is wired into the root contract and lints clean. Pruebas: `sh conformance/acceptance/ars-3.sh`, `npx --yes @stoplight/spectral-cli@6 lint --fail-severity warn openapi/openapi.yaml`. → `feat(openapi): add categories and products [ARS-3-R]`
- [ ] **ARS-4-R: OpenAPI auditoría y exportación.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-3-R. Archivos: `openapi/audit.yaml`, `openapi/jobs.yaml`, `openapi/openapi.yaml`. Aceptación: (1) Audit and jobs define their 5 operationIds and schemas, the CSV result with its exact column header and the Location header, are wired into the root contract, and the full contract has 26 operations and lints clean. Pruebas: `sh conformance/acceptance/ars-4.sh`, `npx --yes @stoplight/spectral-cli@6 lint --fail-severity warn openapi/openapi.yaml`. → `feat(openapi): add audit entries and async exports [ARS-4-R]`
- [ ] **ARS-6-R: Escenarios Hurl de auth.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-2-R. Archivos: `conformance/hurl/auth.hurl`. Aceptación: (1) auth.hurl is valid formatted Hurl that exercises healthCheck, login, refreshToken and logout, with 200, 204, 400, 401 and 422 outcomes, Problem Details, WWW-Authenticate and the base_url variables. Pruebas: `hurlfmt --check conformance/hurl/auth.hurl`, `sh conformance/acceptance/ars-6.sh`. → `test(conformance): add auth scenarios [ARS-6-R]`
- [ ] **ARS-7-R: Escenarios Hurl de RBAC y usuarios.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-2-R. Archivos: `conformance/hurl/rbac.hurl`. Aceptación: (1) rbac.hurl is valid formatted Hurl that exercises the 7 users operations with 201, 204, 403, 404, 409 and 422 outcomes, the field error codes, the self-protection rules and users/me. Pruebas: `hurlfmt --check conformance/hurl/rbac.hurl`, `sh conformance/acceptance/ars-7.sh`. → `test(conformance): add rbac scenarios [ARS-7-R]`
- [ ] **ARS-8-R: Escenarios Hurl de catálogo.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-3-R. Archivos: `conformance/hurl/catalogo.hurl`. Aceptación: (1) catalogo.hurl is valid formatted Hurl that exercises the 10 category and product operations with pagination, filters, sort, 404, 409 and 422 outcomes and the field error codes. Pruebas: `hurlfmt --check conformance/hurl/catalogo.hurl`, `sh conformance/acceptance/ars-8.sh`. → `test(conformance): add catalog scenarios [ARS-8-R]`
- [ ] **ARS-9-R: Escenarios Hurl de auditoría y exportación.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-4-R. Archivos: `conformance/hurl/auditoria.hurl`, `conformance/hurl/exportacion.hurl`. Aceptación: (1) auditoria.hurl and exportacion.hurl are valid formatted Hurl that exercise the 2 audit and 3 export operations, including 202 with Location, job polling, the CSV header and 403, 404 and 422 outcomes. Pruebas: `hurlfmt --check conformance/hurl/auditoria.hurl conformance/hurl/exportacion.hurl`, `sh conformance/acceptance/ars-9.sh`. → `test(conformance): add audit and export scenarios [ARS-9-R]`

## Versiones planificadas

Las versiones aprobadas cuyo plan está listo pueden tener una cola preparada aquí. No es ejecutable hasta que David apruebe iniciar la versión y se cumplan sus dependencias.

<!-- Formato de una cola:

### v0.1: <entrega>

Plan: docs/plan/<fecha>-v0.1-implementacion.md · ADR: docs/adr/0001-<tema>.md · Roadmap: ROADMAP.md

- [ ] **ABC-1: Título corto.** Depende de: nada. Casos: C1, C2. Archivos: src/...
      → feat(scope): subject in english
-->

## Gates externos abiertos

Verificaciones que no se pudieron ejecutar. Se cierran solo con evidencia escrita.
Revisión en cada release con `dcl gate-report`.

(ninguno)

<!-- Formato de un gate:

- [ ] **V01-VERIFY: Qué falta verificar.** **Pendiente, sin evidencia:** motivo y cómo se cerrará.
-->
