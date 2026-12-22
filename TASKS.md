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
- [~] **ARS-13: Corregir escenarios de catálogo, auditoría y 401.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-11-R. Archivos: `conformance/hurl/catalogo.hurl`, `conformance/hurl/auditoria.hurl`, `conformance/hurl/auth.hurl`. Aceptación: (1) every 409 in catalogo.hurl duplicates a category name or sku that the file really created. Pruebas: `sh conformance/acceptance/ars-13.sh c8`. (2) auditoria.hurl finds each audit entry with an action filter, never by list position, since timestamps can tie. Pruebas: `sh conformance/acceptance/ars-13.sh c10`. (3) auth.hurl gets a 401 with WWW-Authenticate and no token for each of the 23 protected operations, with op markers. Pruebas: `sh conformance/acceptance/ars-13.sh c15`. → `fix(conformance): correct duplicate audit order and 401 scenarios [ARS-13]`
- [ ] **ARS-13-S: Sucesora de ARS-13.** Carril S. Aprobada por David; parte del último commit de ARS-13 y completa lo que quedó pendiente. Archivos: `conformance/hurl/auditoria.hurl`, `conformance/hurl/auth.hurl`, `conformance/hurl/catalogo.hurl`, `conformance/README.md`. Aceptación: (1) README.md lists these 23 protected ones and auth.hurl gives each a 401: logout, list/create/get/update/delete of User, Category, Product, getCurrentUser, updateCurrentUser, createProductExport, getJob, getJobResult, list/getAuditEntry. Pruebas: `sh conformance/acceptance/ars-13.sh c15`, `for o in $(grep -h operationId: openapi/*.yaml | awk "{print \$2}" | grep -vxE "healthCheck|login|refreshToken"); do grep -qw $o conformance/README.md || exit 1; done`. → `fix: complete the remaining criterion of ars-13 [ARS-13-S]`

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
