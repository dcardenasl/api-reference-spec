# api-reference-spec: Tareas

Contiene las colas activas y las colas preparadas para versiones planificadas. Lo completado vive en [ARCHIVES.md](ARCHIVES.md).
Reglas en el [protocolo de trabajo](docs/protocols/protocolo-trabajo.md).

## Siguiente paso

v0.1 verificada en `dev` ([informe](docs/verification/v0.1.md)). Falta que David decida la publicación.

## Cola activa

v0.1 en `dev`, sin publicar. ARS-1, ARS-1-S y ARS-13 quedaron cerradas con límite; sus sucesoras (ARS-1-V y ARS-13-S)
completaron lo pendiente.

### v0.1: especificación y suite de conformidad

- [~] **ARS-1: Documento de dominio.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: nada. Archivos: `docs/dominio.md`. Aceptación: (1) el documento define entidades, campos, reglas y los roles admin y user. Pruebas: `grep -q 'admin' docs/dominio.md && grep -q 'audit' docs/dominio.md`. → `docs(domain): define entities rules and roles [ARS-1]`
- [~] **ARS-1-S: Sucesora de ARS-1.** Carril S. Aprobada por David; parte del último commit de ARS-1 y completa lo que quedó pendiente. Archivos: `docs/dominio.md`. Aceptación: (1) docs/dominio.md defines the 7 sections, the 5 entities (User, Category, Product, AuditEntry, Job) as subsections, the admin and user permissions, price_cents and actor_id. Pruebas: `test "$(grep -c '^## ' docs/dominio.md)" = 7`, `for e in User Category Product AuditEntry Job; do grep -q "^### $e$" docs/dominio.md || exit 1; done`, `sed -n '/^## Roles and permissions/,/^## Business rules/p' docs/dominio.md | grep -q '`admin`'`, `sed -n '/^## Roles and permissions/,/^## Business rules/p' docs/dominio.md | grep -q '`user`'`, `grep -q 'price_cents' docs/dominio.md && grep -q 'actor_id' docs/dominio.md`. → `docs: complete the remaining criterion of ars-1 [ARS-1-S]`
- [~] **ARS-13: Corregir escenarios de catálogo, auditoría y 401.** Plan: [v0.1](docs/plan/2026-12-21-v0.1-implementacion.md). Depende de: ARS-11-R. Archivos: `conformance/hurl/catalogo.hurl`, `conformance/hurl/auditoria.hurl`, `conformance/hurl/auth.hurl`. Aceptación: (1) every 409 in catalogo.hurl duplicates a category name or sku that the file really created. Pruebas: `sh conformance/acceptance/ars-13.sh c8`. (2) auditoria.hurl finds each audit entry with an action filter, never by list position, since timestamps can tie. Pruebas: `sh conformance/acceptance/ars-13.sh c10`. (3) auth.hurl gets a 401 with WWW-Authenticate and no token for each of the 23 protected operations, with op markers. Pruebas: `sh conformance/acceptance/ars-13.sh c15`. → `fix(conformance): correct duplicate audit order and 401 scenarios [ARS-13]`
- [~] **ARS-18: CI de publicación y enlaces públicos.** Carril S. Archivos: `.github/`, `README.md`. Aceptación: (1) quality.yml runs on pull requests to main and by hand; release.yml runs on v* tags and by hand with a tag input, and creates the GitHub Release from the CHANGELOG. Pruebas: `python3 .dcl/dcl.py workflow-check`, `grep -q 'tag:' .github/workflows/release.yml`. (2) quality.yml runs the offline lint and coverage checks of the suite with Spectral. Pruebas: `grep -q 'coverage.sh' .github/workflows/quality.yml`. → `ci: add quality and release workflows [ARS-18]`
- [ ] **ARS-18-S: Sucesora de ARS-18.** Carril S. Aprobada por David; parte del último commit de ARS-18 y completa lo que quedó pendiente. Archivos: `.github/`, `README.md`. Aceptación: (1) quality.yml and release.yml trigger as agreed, run Spectral lint and coverage offline and publish CHANGELOG notes, as check-workflows.sh verifies. Pruebas: `sh .github/scripts/check-workflows.sh`. → `ci: complete the remaining criterion of ars-18 [ARS-18-S]`

### v0.1.1: correcciones de la suite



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

- [ ] **V01-SUITE-REAL: Ejecutar la suite contra una implementación.** **Pendiente, sin evidencia:** no existe ninguna API.
  Se cierra cuando la primera referencia (v0.2) pase `sh conformance/run.sh <BASE_URL>` con código 0 y la salida adjunta.
  Tipo: verificacion. Dueño: DCL. Abierto: v0.1.
- [ ] **V01-ANEXO-ACLARAR: Puntos que el Anexo A no fija.** **Pendiente, sin evidencia:** ruta de health, refresh
  desconocido, email mal formado en login, máximo de `q` y `WWW-Authenticate` comparado de forma exacta. Se cierra con
  la decisión de David antes de v0.2.
  Tipo: verificacion. Dueño: David. Abierto: v0.1.
- [ ] **V01-COBERTURA: Reglas del Anexo A sin escenario.** **Pendiente, sin evidencia:** observaciones O-5 y O-6 del
  informe de v0.1. Se cierra con escenarios ejecutados contra v0.2 o con su paso a la Reserva por decisión de David.
  Tipo: verificacion. Dueño: DCL. Abierto: v0.1.
- [ ] **V01-SCRIPTS: Diferencias de los scripts con la guía del plan.** **Pendiente, sin evidencia:** espera de salud de
  `run.sh`, contraseña en la línea de comandos, `HURL_BIN` y `lint.sh --self-test` (O-7 a O-9 del informe). Se cierra con
  los cambios o con la enmienda del plan.
  Tipo: verificacion. Dueño: DCL. Abierto: v0.1.

<!-- Formato de un gate:

- [ ] **V01-VERIFY: Qué falta verificar.** **Pendiente, sin evidencia:** motivo y cómo se cerrará.
-->
